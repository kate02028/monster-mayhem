# Monster Mayhem — Sequence Diagrams

These sequence diagrams show how the client, REST API, authentication/authorisation layer, and MySQL interact for the main system flows.

## 1. Registration and Login

```plantuml
@startuml Sequence_Auth
autonumber
actor User
participant "Client" as C
participant "Auth Controller" as AC
participant "Auth Service" as AS
database "MySQL" as DB

User -> C : Enter username/email/password
C -> AC : POST /api/auth/register
AC -> AS : validate + hash password (bcrypt/Argon2id)
AS -> DB : INSERT INTO users (role=FREE)
AS -> DB : INSERT INTO statistics (0,0,0,0)
DB --> AS : userId
AS --> AC : created user
AC --> C : 201 Created

User -> C : Enter username/password
C -> AC : POST /api/auth/login
AC -> AS : verify password hash
AS -> DB : SELECT user WHERE username=?
DB --> AS : user row
AS -> AS : generate access JWT (15m)\n+ refresh token (hashed)
AS -> DB : store hashed refresh token
AS --> AC : tokens + user info
AC --> C : 200 OK { accessToken, refreshToken, user }
@enduml

@startuml Sequence_CreateGame
autonumber
actor Player
participant "Client" as C
participant "JWT Middleware" as MW
participant "Game Controller" as GC
participant "Game Service" as GS
database "MySQL" as DB

Player -> C : Request create game (capacity, isPrivate)
C -> GC : POST /api/games + Bearer token
GC -> MW : verify token + load user role
MW --> GC : user (FREE / PAID / MODERATOR)

alt capacity > 2 or isPrivate == true
  alt role == FREE
    GC --> C : 403 Forbidden (ROLE_FORBIDDEN)
  else role == PAID or MODERATOR
    GC -> GS : checkActiveGames(userId)
  end
else capacity == 2 and public
  GC -> GS : checkActiveGames(userId)
end

GS -> DB : COUNT active games for user
DB --> GS : count
alt role == FREE and count >= 2
  GS --> GC : limit reached
  GC --> C : 403 Forbidden (ACTIVE_GAME_LIMIT_REACHED)
else allowed
  GS -> DB : INSERT INTO games (status=WAITING, capacity, ...)
  GS -> DB : INSERT INTO game_players (seat=NORTH)
  DB --> GS : gameId
  GS --> GC : game created
  GC --> C : 201 Created
end
@enduml 

@startuml Sequence_JoinGame
autonumber
actor Player
participant "Client" as C
participant "Game Controller" as GC
participant "Game Service" as GS
database "MySQL" as DB

Player -> C : Join game {id} (+ inviteCode if private)
C -> GC : POST /api/games/{id}/join
GC -> GS : lock game row (SELECT ... FOR UPDATE)
GS -> DB : read game + players
alt status != WAITING
  GC --> C : 409 Conflict
else private and inviteCode mismatch
  GC --> C : 403 Forbidden
else allowed
  GS -> DB : INSERT INTO game_players\n(assign next seat)
  GS -> DB : count players
  alt players == capacity
    GS -> GS : compute turn_order (all 0 pieces → random)
    GS -> DB : UPDATE games SET status=IN_PROGRESS,\nround_number=1, turn_order=..., turn_started_at=NOW()
  end
  GS --> GC : updated game state
  GC --> C : 200 OK
end
@enduml

@startuml Sequence_TurnAction
autonumber
actor Player
participant "Client" as C
participant "Game Controller" as GC
participant "Move Validator" as MV
participant "Collision Engine" as CE
participant "Turn/Round Engine" as TRE
database "MySQL" as DB

Player -> C : Place / Move / Ability / End Turn
C -> GC : POST /api/games/{id}/actions
GC -> DB : BEGIN; SELECT * FROM games WHERE id=? FOR UPDATE

GC -> MV : validate request
note right of MV
  Check order:
  1. Auth + not suspended
  2. Player belongs to game
  3. Game IN_PROGRESS
  4. Current turn player
  5. Piece ownership
  6. can_move / ability_used
  7. Geometry + blocker path
  8. Edge/empty square (PLACE)
  9. Not already placed this turn
end note

alt validation fails
  MV --> GC : error code (403 / 409 / 422)
  GC -> DB : ROLLBACK
  GC --> C : error JSON
else valid
  alt MOVE onto occupied square
    GC -> CE : resolve collision
    CE -> DB : UPDATE pieces SET is_on_board=false
    CE -> DB : UPDATE game_players pieces_removed+1
    CE -> DB : INSERT INTO moves (REMOVE)
  end

  GC -> DB : UPDATE piece position / can_move=false
  GC -> DB : INSERT INTO moves (PLACE/MOVE/END_TURN)

  GC -> TRE : check eliminated (pieces_removed >= 10)
  alt player eliminated
    TRE -> DB : remove remaining pieces + mark is_eliminated=true
  end

  alt <= 1 non-eliminated players remain
    TRE -> DB : UPDATE games SET status=FINISHED, winner_id=...
    TRE -> DB : UPDATE statistics (games_played, wins, losses)
  else next player exists
    TRE -> DB : UPDATE games current_turn_index+1, turn_started_at=NOW()
  else all players took turn
    TRE -> TRE : run 5-step round reset
    TRE -> DB : UPDATE games round_number+1, new turn_order,\ncurrent_turn_index=0, turn_started_at=NOW()
    TRE -> DB : reset pieces.can_move=true, ability_used=false
    TRE -> DB : reset game_players.has_placed_this_turn=false
  end

  GC -> DB : COMMIT
  GC --> C : 200 OK updated game state
end
@enduml

@startuml Sequence_Poll
autonumber
participant "Client" as C
participant "Game Controller" as GC
participant "Auth Middleware" as MW
database "MySQL" as DB

loop Every 2 seconds while game in progress
  C -> GC : GET /api/games/{id}\nIf-None-Match: "version"
  GC -> MW : verify token
  MW --> GC : user
  GC -> DB : SELECT game, players, pieces
  alt user is moderator or participant
    alt version unchanged
      GC --> C : 304 Not Modified
    else version changed
      GC --> C : 200 OK + ETag + current state
    end
  else not participant and not moderator
    GC --> C : 403 Forbidden
  end
end
@enduml

@startuml Sequence_Moderation
autonumber
actor Moderator
participant "Client" as C
participant "Role Middleware" as RM
participant "Admin Controller" as AD
database "MySQL" as DB

Moderator -> C : Suspend / Reinstate / Change role / End game
C -> AD : POST/PATCH request
AD -> RM : requireRole(MODERATOR)
alt not moderator
  RM --> AD : forbidden
  AD --> C : 403 Forbidden
else moderator
  AD -> DB : UPDATE users / games
  DB --> AD : success
  AD --> C : 200 OK
end
@enduml

