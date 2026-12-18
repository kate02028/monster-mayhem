# Monster Mayhem

Turn-based multiplayer grid game for StoneStar (2-4 players, 10x10 board, Vampire / Werewolf / Ghost).

## Repository Layout

- `docs/` - Complete OOAD design documentation, UML diagrams, and IO guide
- `db/migrations/` - MySQL schema migration (`001_initial_schema.sql`)
- `db/seeds/` - Seed users for FREE, PAID, MODERATOR (`001_seed_users.sql`)
- `server/` - REST API server (next implementation phase)
- `client/` - Web client (next implementation phase)

## Design Documentation Order

1. `docs/01-design-decisions.md` - All rules, edge cases, and assumptions
2. `docs/02-domain-model.png` / `.puml` - UML class diagram
3. `docs/03-erd.md` - Database mapping (ERD)
4. `docs/04-api-contract.md` - REST endpoints, permissions, and HTTP status codes
5. `docs/05-state-machine.md` - Game, round reset, turn flow, collision table
6. `docs/06-use-case-analysis.md` + `docs/06-use-case-diagram.png` - Actors, use cases, traceability
7. `docs/07-sequence-diagrams.md` + `docs/07-seq-*.png` - Auth, create/join, turn action, polling, moderation
8. `docs/08-architecture-and-testing.md` + `docs/08-architecture-diagram.png` - Architecture, challenges, T-01 to T-20 tests
9. `docs/09-ai-declaration.md` - AI Fluency Framework appendix
10. `docs/10-onboarding-and-io-guide.md` - Onboarding for Sam and Interactive Oral prep

## Additional Features Implemented in Design

- F1: Monster special abilities (Vampire Blood Rush, Werewolf Pounce, Ghost Phase)
- F2: 90-second turn timer (lazy expiry on server)
- F3: Replay viewer (append-only moves) and leaderboard

## Seed Users (after running migrations and seeds)

| Username | Role | Password |
|---|---|---|
| `free_player` | FREE | `password123` |
| `paid_player` | PAID | `password123` |
| `mod_player` | MODERATOR | `password123` |