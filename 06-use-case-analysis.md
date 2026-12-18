# Monster Mayhem — Use Case Analysis

## 1. Actors

| Actor | Type | Description |
|---|---|---|
| Guest | Primary | Unauthenticated user who can register or log in. |
| Player (FREE) | Primary | Can manage own stats, join public games, create 2-player public games (max 2 active). |
| Paid Player | Primary (specialised Player) | Can additionally create 3–4 player games and private invite-only games; unlimited active games. |
| Moderator | Primary | Can view any game, end a game early, suspend/reinstate users, and change user roles. |
| Turn Timer | Secondary / System | Triggers automatic turn end when 90 seconds expire. |
| Authentication Service | Secondary / System | Validates JWT / refresh tokens and enforces role permissions. |

## 2. Use Case Diagram

```plantuml
@startuml MonsterMayhem_UseCases
left to right direction
skinparam packageStyle rectangle
skinparam shadowing false

actor "Guest" as Guest
actor "Player (FREE)" as Free
actor "Paid Player" as Paid
actor "Moderator" as Mod
actor "Turn Timer\n(System)" as Timer

Paid -|> Free

rectangle "Monster Mayhem System" {
  usecase "Register / Log in / Log out" as UC_Auth
  usecase "View Own Statistics" as UC_Stats
  usecase "Join Public Game" as UC_JoinPub
  usecase "Create 2-Player Game" as UC_Create2
  usecase "Create 3- or 4-Player Game" as UC_Create34
  usecase "Create Private Invite-Only Game" as UC_CreatePriv
  usecase "Submit Turn Action\n(Place / Move / Ability / End)" as UC_Turn
  usecase "Validate Move on Server" as UC_Validate
  usecase "Resolve Collision" as UC_Collision
  usecase "Check Elimination & Win" as UC_Win
  usecase "Poll Game State" as UC_Poll
  usecase "View Replay / Move History" as UC_Replay
  usecase "View Leaderboard" as UC_Leader
  usecase "View Any Game (Read-Only)" as UC_ViewAny
  usecase "End Game Early" as UC_EndEarly
  usecase "Suspend / Reinstate User" as UC_Suspend
  usecase "Change User Role" as UC_Role
}

Guest --> UC_Auth
Free --> UC_Auth
Free --> UC_Stats
Free --> UC_JoinPub
Free --> UC_Create2
Free --> UC_Turn
Free --> UC_Poll
Free --> UC_Replay
Free --> UC_Leader

Paid --> UC_Create34
Paid --> UC_CreatePriv

Mod --> UC_ViewAny
Mod --> UC_EndEarly
Mod --> UC_Suspend
Mod --> UC_Role
Mod --> UC_Poll

UC_Turn ..> UC_Validate : <<include>>
UC_Validate ..> UC_Collision : <<include>>\n(if destination occupied)
UC_Collision ..> UC_Win : <<include>>
Timer --> UC_Turn : auto END_TURN
@enduml