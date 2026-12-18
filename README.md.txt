# Server (REST API)

Implementation phase for the Monster Mayhem backend.

Planned stack:
- Node.js + Express
- MySQL 8
- JWT authentication + bcrypt password hashing

Key responsibilities:
- Server-authoritative move validation
- Role-based permissions (FREE / PAID / MODERATOR)
- Transactional game state updates (SELECT ... FOR UPDATE)
- Polling endpoint GET /api/games/{id}

See ../docs/04-api-contract.md, ../docs/05-state-machine.md, and ../db/migrations/001_initial_schema.sql.