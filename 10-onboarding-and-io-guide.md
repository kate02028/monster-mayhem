# Monster Mayhem — Onboarding Guide for Sam & Interactive Oral Prep

## 1. Welcome Sam — 60-Second Project Summary
Welcome to the Monster Mayhem team. We are building the initial system design for StoneStar:
- **Game:** Turn-based, 2–4 players on a 10×10 grid, each player owns one edge (seat).
- **Monsters:** Vampire, Werewolf, Ghost with a rock-paper-scissors collision cycle.
- **Rounds/Turns:** One turn per player per round; order is ascending by active monster count, ties broken randomly.
- **Server:** Single source of truth; MySQL persistence; REST API with polling; JWT auth and role-based permissions.
- **Current phase:** Complete OOAD design (`docs/01`–`09`), MySQL migrations and seeds, ready for review and implementation.

## 2. Where Everything Lives (Repo Map)
- `docs/01-design-decisions.md` — Rulebook and edge-case decisions (start here).
- `docs/02-domain-model.png` / `.puml` — UML class diagram and data model.
- `docs/03-erd.md` — How the domain maps to MySQL tables.
- `docs/04-api-contract.md` — REST endpoints, request/response shapes, HTTP status codes.
- `docs/05-state-machine.md` — Game lifecycle, round reset, turn flow, collision table.
- `docs/06-use-case-analysis.md` — Actors, use case diagram, UC specs, requirement traceability.
- `docs/07-sequence-diagrams.md` — Auth, game creation/join, turn validation, polling, moderation.
- `docs/08-architecture-and-testing.md` — Layered architecture, challenges/solutions, T-01 to T-20 test matrix.
- `docs/09-ai-declaration.md` — AI Fluency Framework appendix.
- `db/migrations/001_initial_schema.sql` — MySQL schema.
- `db/seeds/001_seed_users.sql` — Seed users for FREE, PAID, MODERATOR.

## 3. Key Design Decisions to Know (Why We Built It This Way)
1. **Server authority:** All move legality, turn order, collisions, timers, and permissions are checked on the server inside a transaction (`SELECT ... FOR UPDATE` on the game row).
2. **Collision is always pairwise:** Placement requires an empty square and every move resolves its destination immediately, so a square never holds 3+ monsters.
3. **Round reset (5 steps):** Increment round → recompute/persist random-broken turn order → reset `can_move=true` & `ability_used=false` → reset `has_placed_this_turn=false` → set `current_turn_index=0` and `turn_started_at=now`.
4. **Newly placed monsters wait:** Created with `can_move=false`; they become movable at the next round reset.
5. **Lazy 90-second turn timer:** No background scheduler; any request touching the game checks `turn_started_at` and auto-applies `END_TURN` if expired (restart-safe).
6. **Zero survivors = draw:** `winner_id = NULL`; statistics record a draw.
7. **Role enforcement:** Middleware checks `FREE` vs `PAID` vs `MODERATOR`; active-game limit (2 for FREE) checked on create and join.

## 4. Three Additional Features (Our Choices)
- **F1 — Monster Special Abilities:** Once per round per piece in place of a normal move:
  - Vampire *Blood Rush*: diagonal up to 3 squares.
  - Werewolf *Pounce*: orthogonal exactly 2 squares, ignores intervening blockers.
  - Ghost *Phase*: orthogonal any distance, ignores enemy blockers.
- **F2 — Turn Timer:** 90-second limit, lazily enforced by server.
- **F3 — Replay Viewer & Leaderboard:** Append-only `moves` history powers replay; `statistics` powers leaderboard.

## 5. Future Ideas (To Discuss With Sam)
- Configurable turn timer per game (60s / 90s / 120s).
- Spectator mode for eliminated players.
- Draw/surrender offers between players.
- Hexagonal board variant (optional per brief).
- Optional WebSocket push if polling load grows.

## 6. Interactive Oral — How to Contribute Professionally
Remember the IO is 25% of this CA:
- **Knowledge (25% of IO):** Be able to explain any rule or diagram in `docs/01`–`08`.
- **Sharing examples (25%):** Point to concrete files/decisions (e.g., collision table, 5-step round reset, T-01–T-20 tests).
- **Demonstrating value (25%):** Explain *why* decisions matter (server authority, MySQL persistence, correct status codes, testability).
- **Free-flowing professional conversation (25%):** Listen actively, build on teammates' points ("Building on what [Teammate] said about collision…"), invite Sam in ("Sam, that connects to our challenge #2…"), keep it structured.

### Suggested conversation flow
1. Tuguldur Azzaya (2024418):** Welcome Sam, give 60-second project overview, show repo structure (`01`, `02`)
2. Tsolmon Jargalkhaihan (2024520) :** Walk through game rules and domain model (`03`, `04` `05`).
3. Khongorzul Oktyabri (2024259):** Explain DB schema + server authority + API status codes (`06`, `07``08`).
4. All members:(`09`, `10`)
4. **All:** Discuss challenges, solutions, future ideas, and invite Sam's questions.
