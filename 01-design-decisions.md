# Monster Mayhem — Design Decisions & Assumptions

| | |
|---|---|
| Version | 1.0 (final for v1 scope) |
| Owner | [Team name] |
| Publisher | StoneStar |
| Status | Agreed — changes require a new version |
| Related docs | `02-domain-model.puml`, `03-erd.md`, `04-api-contract.md`, `05-state-machine.md` |
## 0. How to use this document

Every ambiguity in the StoneStar brief is resolved here. If the code and this document
disagree, one of them is a bug. New team members read this first, then the domain model.

Each rule is written so it can be turned directly into a test case.

## 1. Glossary

| Term | Meaning |
|---|---|
| Square | One cell of the 10×10 board, identified by `(x, y)` |
| Edge | One side of the board: NORTH, EAST, SOUTH, WEST |
| Seat | The edge a player owns for the whole game |
| Piece / Monster | A Vampire, Werewolf or Ghost owned by exactly one player |
| Round | One turn for each non-eliminated player, in the round's turn order |
| Turn | One player's opportunity to place at most one monster and move their monsters |
| Move | A single server-accepted action: PLACE, MOVE, REMOVE, END_TURN, FORFEIT |
| Collision | Two monsters occupying the same square after a move |
| Active game | A game with status WAITING or IN_PROGRESS that the user is a participant in |

## 2. Board and coordinate system

- The board is a **10×10 grid of squares** (not hexagons).
- Coordinates: `x` = column, `0..9` left to right. `y` = row, `0..9` top to bottom.
- Edges: `NORTH` = `y = 0`, `SOUTH` = `y = 9`, `WEST` = `x = 0`, `EAST` = `x = 9`.
- Corner squares belong to **both** adjacent edges. `(0,0)` is on NORTH and WEST.
- Squares are addressed by value. There is no `square` table; the board is implicit.

## 3. Players, seats and sides

- A game has **2, 3 or 4 players**. Capacity is chosen at creation and fixed.
- Each player owns exactly one side of the board for the whole game (their seat).
- Seat assignment is deterministic, by join order:

| Capacity | Seats used, in join order |
|---|---|
| 2 | NORTH, SOUTH |
| 3 | NORTH, EAST, SOUTH |
| 4 | NORTH, EAST, SOUTH, WEST |

- Seat is stored on the game-player record. It never changes.

## 4. Monsters

- Three types: `VAMPIRE`, `WEREWOLF`, `GHOST`.
- There is no cost, no hand, no deck and no per-type limit. A player may place any
  type any number of times, subject only to the placement rules in §8.
- Every piece is a unique database row with an owner and a board position.

## 5. Game lifecycle
