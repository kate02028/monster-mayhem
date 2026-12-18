# Monster Mayhem — Entity-Relationship Diagram (ERD) & Database Schema

This document translates the Domain Model into the physical MySQL database schema.

## 1. Table Mapping

| Domain Class | Database Table | Purpose |
|---|---|---|
| User | `users` | Stores credentials and global roles. |
| Statistics | `statistics` | 1-to-1 with User. Tracks overall win/loss record. |
| Game | `games` | Tracks game state, turn order, and lifecycle. |
| GamePlayer | `game_players` | Many-to-many join between Users and Games. |
| Piece | `pieces` | The monsters on the board. |
| Move | `moves` | Append-only history of everything that happened. |

## 2. Key Database Design Decisions
- **Primary Keys:** All tables use `BIGINT AUTO_INCREMENT` for IDs.
- **Enums:** We use MySQL `ENUM` types for `role`, `status`, `seat`, `monster_type`, `move_type`, and `move_result` to enforce data integrity.
- **Transactions:** Every game mutation (moving a piece) must happen inside a transaction with `SELECT ... FOR UPDATE` on the `games` table to prevent race conditions.
- **The 10x10 Board:** Squares are not their own table. A piece's position is just `(x, y)` integers on the `pieces` table.
- **Board Invariant:** No two active pieces can occupy the same `(x, y)` square in the same game. We enforce this via server-side validation inside the transaction, and a unique index on `(game_id, x, y)` for active pieces (using a generated column or application logic).

## 3. Indexes
- `users.username` (Unique)
- `users.email` (Unique)
- `games.invite_code` (Unique)
- `pieces (game_id, x, y)` (Index to quickly find pieces on a square)
- `moves.game_id` (Index to quickly fetch history for replays)