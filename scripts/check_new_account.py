"""Registers a brand-new player and walks through the game as the frontend does, checking every step
against the official values of the rulebook (section 14). Exits with status 1 if a step fails.

The player is left in the database as check_<suffix>@check.local, so it is easy to recognise.

Usage: python3 scripts/check_new_account.py [API base URL, default http://localhost:8080/api]
"""
import json
import sys
import time
import urllib.error
import urllib.request
import uuid

API = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8080/api"
PASSWORD = "check-account-1"

WELCOME_CREDITS = 500
FIRST_DAILY_BONUS = 10
MATCH_WIN_CREDITS = 50
STARTING_HEALTH = 1500
MAX_TURNS = 20
STARTER_COPIES = {"Comune": 2, "Rara": 1}
STARTER_CARDS_PER_RARITY = {"Comune": 40, "Rara": 20}
STARTER_EFFECT_CARDS = 3
DECK_FIGHTERS = 10
DECK_EFFECT_CARDS = 2
SUBCARD_SLOTS = {"Comune": 3, "Rara": 2, "Epica": 1, "Leggendaria": 0}
BASE_PACK = {"name": "Pacchetto Base", "price": 100, "fighters": {"Comune": 4, "Rara": 1}, "effect_cards": 1}


class CheckFailed(Exception):
    pass


def call(method, path, body=None, token=None, headers=None):
    request = urllib.request.Request(API + path, method=method,
                                     data=json.dumps(body).encode() if body is not None else None)
    request.add_header("Content-Type", "application/json")
    if token:
        request.add_header("Authorization", "Bearer " + token)
    for name, value in (headers or {}).items():
        request.add_header(name, value)
    try:
        with urllib.request.urlopen(request) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw else None
    except urllib.error.HTTPError as error:
        raw = error.read()
        return error.code, raw.decode(errors="replace")[:300]


def expect(condition, message):
    if not condition:
        raise CheckFailed(message)


def expect_status(response, status, action):
    actual, body = response
    expect(actual == status, f"{action}: expected HTTP {status}, got {actual} {body}")
    return body


def register_new_player():
    nickname = "check_" + format(time.time_ns() // 1_000_000, "x")[-10:]
    email = f"{nickname}@check.local"
    expect_status(call("POST", "/auth/register", {"nickname": nickname, "email": email, "password": PASSWORD}),
                  201, "registration")
    session = expect_status(call("POST", "/auth/login", {"email": email, "password": PASSWORD}), 200, "login")
    return {"nickname": nickname, "token": session["accessToken"]}


def check_profile(player):
    profile = expect_status(call("GET", "/me", token=player["token"]), 200, "profile")
    expect(profile["nickname"] == player["nickname"] and profile["role"] == "PLAYER",
           f"profile: unexpected {profile}")


def check_welcome_credits(player):
    credits = expect_status(call("GET", "/me/credits", token=player["token"]), 200, "credits")
    expect(credits["balance"] == WELCOME_CREDITS,
           f"welcome credits: expected {WELCOME_CREDITS}, got {credits['balance']}")


def starter_collection(player):
    page = expect_status(call("GET", "/me/collection?size=100", token=player["token"]), 200, "collection")
    collection = page["content"]
    for rarity, count in STARTER_CARDS_PER_RARITY.items():
        cards = [card for card in collection if card["rarity"] == rarity]
        expect(len(cards) == count, f"starter collection: expected {count} {rarity} cards, got {len(cards)}")
        wrong = [card["code"] for card in cards if card["quantity"] != STARTER_COPIES[rarity]]
        expect(not wrong, f"starter collection: {rarity} cards without {STARTER_COPIES[rarity]} copies: {wrong}")
    others = [card["code"] for card in collection if card["rarity"] not in STARTER_COPIES]
    expect(not others, f"starter collection: unexpected Epic or Legendary cards {others}")
    return collection


def owned_effect_codes(player):
    effects = expect_status(call("GET", "/me/effect-cards", token=player["token"]), 200, "owned effect cards")
    return [effect["code"] for effect in effects]


def check_starter_effects(player):
    owned = owned_effect_codes(player)
    catalog = {effect["code"] for effect in expect_status(call("GET", "/effect-cards"), 200, "effect catalog")}
    expect(len(owned) == STARTER_EFFECT_CARDS and len(set(owned)) == STARTER_EFFECT_CARDS,
           f"starter effect cards: expected {STARTER_EFFECT_CARDS} different cards, got {owned}")
    expect(set(owned) <= catalog, f"starter effect cards: unknown codes {set(owned) - catalog}")
    return owned, catalog


def deck_fighters(collection):
    faction = collection[0]["faction"]
    owned = [card for card in collection if card["faction"] == faction]
    rares = [card for card in owned if card["rarity"] == "Rara"][:2]
    commons = [card for card in owned if card["rarity"] == "Comune"][:DECK_FIGHTERS - len(rares)]
    subcards = [subcard["code"] for subcard in expect_status(call("GET", "/subcards"), 200, "sub-cards")]
    return [{"cardId": card["cardId"], "copies": 1, "subcards": subcards[:SUBCARD_SLOTS[card["rarity"]]]}
            for card in rares + commons]


def is_valid_deck(player, deck):
    result = expect_status(call("POST", "/me/decks/validate", deck, player["token"]), 200, "deck validation")
    return result["valid"]


def check_deck_rules(player, collection, owned_effects, catalog):
    fighters = deck_fighters(collection)
    not_owned = sorted(catalog - set(owned_effects))[0]
    expect(not is_valid_deck(player, {"name": "x", "cards": fighters, "effects": owned_effects[:1]}),
           "deck rules: a deck with one effect card was accepted")
    expect(not is_valid_deck(player, {"name": "x", "cards": fighters, "effects": [owned_effects[0]] * 2}),
           "deck rules: a deck with the same effect card twice was accepted")
    expect(not is_valid_deck(player, {"name": "x", "cards": fighters, "effects": [owned_effects[0], not_owned]}),
           "deck rules: a deck with an effect card the player does not own was accepted")
    deck = {"name": "Check deck", "cards": fighters, "effects": owned_effects[:DECK_EFFECT_CARDS]}
    expect(is_valid_deck(player, deck), "deck rules: a valid deck was rejected")
    created = expect_status(call("POST", "/me/decks", deck, player["token"]), 201, "deck creation")
    return created["id"]


def check_daily_bonus(player):
    claim = expect_status(call("POST", "/me/credits/daily", token=player["token"]), 200, "daily bonus")
    expect(claim["amount"] == FIRST_DAILY_BONUS and claim["streak"] == 1,
           f"daily bonus: expected {FIRST_DAILY_BONUS} credits on day 1, got {claim}")
    return claim["amount"]


def play_quick_match(player, deck_id, mode):
    match = expect_status(call("POST", "/matches/quick", {"deckId": deck_id, "mode": mode}, player["token"]),
                          201, f"{mode.lower()} quick match")
    log = match["log"]
    expect(match["status"] == "FINISHED", f"{mode.lower()} match: status {match['status']}")
    expect(log["startingHealth"] == STARTING_HEALTH,
           f"{mode.lower()} match: starting health {log['startingHealth']}, expected {STARTING_HEALTH}")
    turns = max((turn["turnNumber"] for turn in log["turns"]), default=0)
    expect(turns <= MAX_TURNS, f"{mode.lower()} match: {turns} turns, limit {MAX_TURNS}")
    return match


def check_matches(player, deck_id, owned_effects):
    base = play_quick_match(player, deck_id, "BASE")
    advanced = play_quick_match(player, deck_id, "ADVANCED")
    played = sorted(effect["code"] for effect in advanced["challengerEffects"] or [])
    expect(played == sorted(owned_effects[:DECK_EFFECT_CARDS]),
           f"advanced match: deck effect cards {owned_effects[:DECK_EFFECT_CARDS]} not in play, got {played}")
    return sum(1 for match in (base, advanced) if match["winnerNickname"] == player["nickname"])


def check_base_pack(player, owned_effects):
    packs = expect_status(call("GET", "/packs"), 200, "packs")
    pack = next((pack for pack in packs if pack["name"] == BASE_PACK["name"]), None)
    expect(pack is not None, f"packs: {BASE_PACK['name']} missing")
    expect(pack["price"] == BASE_PACK["price"], f"base pack: price {pack['price']}, expected {BASE_PACK['price']}")
    opening = expect_status(call("POST", f"/packs/{pack['id']}/open", token=player["token"],
                                 headers={"Idempotency-Key": str(uuid.uuid4())}), 200, "base pack opening")
    for rarity, count in BASE_PACK["fighters"].items():
        got = sum(1 for card in opening["cards"] if card["rarity"] == rarity)
        expect(got == count, f"base pack: {got} {rarity} cards, expected {count}")
    new_effects = set(owned_effect_codes(player)) - set(owned_effects)
    expect(len(new_effects) == BASE_PACK["effect_cards"],
           f"base pack: {len(new_effects)} new effect cards, expected {BASE_PACK['effect_cards']}")
    return pack["price"]


def check_final_balance(player, expected):
    balance = expect_status(call("GET", "/me/credits", token=player["token"]), 200, "credits")["balance"]
    expect(balance == expected, f"credits: balance {balance}, expected {expected}")


def main():
    failures = []

    def step(name, action, *args):
        try:
            result = action(*args)
            print(f"  ok    {name}")
            return result
        except CheckFailed as failure:
            print(f"  FAIL  {name}: {failure}")
            failures.append(name)
            return None

    print(f"New account check against {API}")
    player = step("registration and login", register_new_player)
    if player is None:
        return 1
    step("profile", check_profile, player)
    step("welcome credits", check_welcome_credits, player)
    collection = step("starter collection", starter_collection, player)
    effects = step("starter effect cards", check_starter_effects, player)
    expected_balance = WELCOME_CREDITS
    if collection and effects:
        owned_effects, catalog = effects
        deck_id = step("deck rules", check_deck_rules, player, collection, owned_effects, catalog)
        expected_balance += step("daily bonus", check_daily_bonus, player) or 0
        if deck_id:
            wins = step("base and advanced matches", check_matches, player, deck_id, owned_effects)
            expected_balance += MATCH_WIN_CREDITS * (wins or 0)
        expected_balance -= step("base pack", check_base_pack, player, owned_effects) or 0
    if not failures:
        step("credit balance", check_final_balance, player, expected_balance)
    if failures:
        print(f"New account check FAILED ({len(failures)}): {', '.join(failures)}  [player {player['nickname']}]")
        return 1
    print(f"New account check passed  [player {player['nickname']}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
