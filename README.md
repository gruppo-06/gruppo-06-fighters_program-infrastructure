# Fighters Program — infrastructure

Development environment and demo database of Fighters Program. The game itself lives in the sibling repositories:

```
laboratorio_integrato_its/
├── gruppo-06-fighters_program-backend
├── gruppo-06-fighters_program-frontend
└── gruppo-06-fighters_program-infrastructure   ← this one
```

## Requirements

- Docker path (`docker compose up --build`): only Docker **or** Podman, with compose
- `scripts/dev.sh` path: Docker or Podman (the script uses whichever it finds), plus Java 21 (the backend runs with its
  Maven wrapper), Node.js 24 (the frontend), `python3`, `curl`, `openssl` and `ss` (standard on Linux)

## Start the whole game with Docker

```bash
docker compose up --build
```

With Podman, run `podman compose up --build` instead.

The game needs only Docker or Podman with compose, and the three repositories cloned side by side as in the tree above
(otherwise set `BACKEND_DIR` and `FRONTEND_DIR` in `.env`). The first build takes several minutes, because Maven and npm
download their dependencies.

Once the containers are up:

- game: `http://localhost:5173` (player area: `http://localhost:5173/app`)
- API: `http://localhost:8080/api`, Swagger at `http://localhost:8080/swagger-ui.html`

The `seed` service creates the demo players of the [Demo data](#demo-data) section and then runs the
[new account check](#new-account-check). Its output is in `docker compose logs seed`. Set `CHECK_NEW_ACCOUNT=false` in
`.env` to skip the check. The JWT key is generated once into the `fighters-docker-secrets` volume and reused by the
following starts.

The frontend API URL (`VITE_API_URL`) is fixed at build time: after changing it in `.env`, run `docker compose up --build`
again.

| Command | What it does |
|---|---|
| `docker compose up --build -d` | Build and start everything in the background |
| `docker compose logs -f backend` | Follow the backend log (`docker compose logs seed` shows the seed and check output) |
| `docker compose down` | Stop the containers (data kept) |
| `docker compose down -v` | Stop the containers and delete the database, the card illustrations and the JWT key |

Docker and `scripts/dev.sh` use the same ports (5173, 8080 and the database and cache ports), so stop one before
starting the other.

## Development with hot reload (scripts/dev.sh)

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
