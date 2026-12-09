# Decision Log

Significant decisions for this project. Newest at the bottom. Entries are never deleted.

---

## 001 — Run the whole game with Docker Compose
- **Date:** 2026-12-04
- **Status:** Accepted
- **Context:** Starting the game needed Java 21, Node 24 and Python on the host; the delivery and new team members need one command.
- **Decision:** Backend and frontend each own a multi-stage Dockerfile; the infrastructure compose builds them from the sibling repositories, generates the JWT key in a volume, seeds the demo data and checks a new account. scripts/dev.sh stays for hot-reload development.
- **Alternatives:** All Dockerfiles in the infrastructure repo (rejected: the image would drift from the code it builds); prebuilt images on a registry (rejected for now: no publishing pipeline yet).
- **Consequences:** Three repositories must be cloned side by side; the first build takes several minutes; the frontend API URL is fixed at build time.

## Verification (run by Conductor)
All verification commands passed (exit 0); what they check is settled.
- `grep -q '^## Start the whole game with Docker' README.md`: exit 0
```
```
- `grep -q '^## Development with hot reload (scripts/dev.sh)' README.md`: exit 0
```
```
- `grep -q '^## 001 — Run the whole game with Docker Compose' docs/decisions.md`: exit 0
```
```
