# Fighters Program — infrastructure

Development environment and demo database of Fighters Program. The game itself lives in the sibling repositories:

```
laboratorio_integrato_its/
├── gruppo-06-fighters_program-backend
├── gruppo-06-fighters_program-frontend
└── gruppo-06-fighters_program-infrastructure   ← this one
```

## Requirements

- Docker **or** Podman (the script uses whichever it finds)
- Java 21 (the backend runs with its Maven wrapper) and Node.js 24 (the frontend)
- `python3`, `curl`, `openssl`, `ss` (standard on Linux)

## Start everything

```bash
cp .env.example .env        # optional: change ports, admin account, paths
scripts/dev.sh start
```

It starts Postgres 17 and Redis 7 in containers, then the backend (`http://localhost:8080`, Swagger at
`/swagger-ui.html`) and the frontend (`http://localhost:5173/app`) with the advanced mode on, creates the demo players
and checks that a brand-new account works (see below). The first start compiles the backend and takes a few minutes.
Run it again at any time: what is already running or already seeded is skipped.

| Command | What it does |
|---|---|
| `scripts/dev.sh start` | Start containers, backend and frontend, seed the demo data and check a new account |
| `scripts/dev.sh stop` | Stop backend, frontend and containers (data kept) |
| `scripts/dev.sh reset` | Stop and delete the database volume and the local state |
| `scripts/dev.sh seed` | Create the demo data through the API (skips what already exists) |
| `scripts/dev.sh check` | Register a new player and compare it with the rulebook values |
| `scripts/dev.sh db:restore` | Load `database/demo/fighters-demo.sql` into the database and start |
| `scripts/dev.sh db:dump` | Rewrite `database/demo/fighters-demo.sql` from the running database |

Logs and local state (generated JWT key, card illustrations) are in `~/.local/share/fighters-dev/`.
`compose.yaml` describes the same database and cache if you prefer `docker compose up -d`.

## Demo data

| Player | Email | Deck |
|---|---|---|
| sara | `sara@fighters.demo` | Furia del Sud (Africana), best sub-cards per class |
| marco | `marco@fighters.demo` | Muro d'Acciaio (Eurasiatica), alternative sub-cards |
| giulia | `giulia@fighters.demo` | Vento dell'Ovest (Panamericana) |
| luca | `luca@fighters.demo` | Lama d'Oriente (Euroatlantica) |

Password of every demo player: `fighters-demo-1`. Every deck holds two of the player's effect cards. The seed also
plays three matches (one base, two advanced) and leaves a pending friend request from sara to marco. The admin account is created only if `ADMIN_PASSWORD` is set in
`.env`.

`database/demo/fighters-demo.sql` is a full dump (schema, data and Flyway history) of that seeded database, so the
team and the final delivery start from the same state.

> **Demo only.** The dump contains the password hashes of the demo accounts, whose password is public. Never load it
> into a production database.

## New account check

`scripts/dev.sh check` (also run at the end of `start`) registers a new player, `check_<suffix>@check.local`, and goes
through the game as the frontend does, comparing each step with the official values of the rulebook (section 14):

- 500 welcome credits; starter collection with 2 copies of every Common, 1 of every Rare and 3 different effect cards
- deck rules: 10 Fighters and 2 different owned effect cards, sub-cards within the rarity slots
- daily bonus of 10 credits on the first day
- a base and an advanced quick match, starting from 1500 health and within 20 turns, with the deck effect cards in
  the advanced one
- Base pack: 100 credits for 4 Commons, 1 Rare and 1 effect card the player does not own yet
- the final balance, including 50 credits for every match won

A failing step is printed with the value found; `start` still leaves the environment running but exits with an
error. The check players stay in the database; `CHECK_NEW_ACCOUNT=false` in `.env` turns the check off in `start`.

## When the backend adds a migration

The dump is tied to the migrations it contains. After a new `V<n>__*.sql` is merged in the backend:

```bash
scripts/dev.sh reset && CHECK_NEW_ACCOUNT=false scripts/dev.sh start   # fresh database + seed, no check player
scripts/dev.sh db:dump                         # refresh the versioned dump
```

and commit the new `database/demo/fighters-demo.sql`. Loading an old dump into a newer backend also works: Flyway
applies the missing migrations at startup.

## Notes

- Tests of the backend must never point at this database (port 5432 by default): they leave test users behind.
  Use another database or port for them.
