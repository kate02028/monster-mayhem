# Monster Mayhem — Architecture, Design Challenges & System Testing

## 1. System Architecture (Layered REST Design)

```plantuml
@startuml MonsterMayhem_Architecture
skinparam componentStyle rectangle
skinparam shadowing false

package "Client (Web Frontend)" {
  [Polling UI] as UI
  [Client-side Move Preview] as Preview
}

package "REST API Server (Node.js / Express)" {
  [Auth & JWT Middleware] as AuthMW
  [Role Permission Middleware] as RoleMW
  [Auth Controller] as AuthCtrl
  [Game Controller] as GameCtrl
  [Admin/Moderator Controller] as AdminCtrl
  [Move Validator] as Validator
  [Collision & Win Engine] as Engine
  [Turn / Round Manager] as TurnMgr
}

database "MySQL 8 (Source of Truth)" {
  [users / statistics] as DBUsers
  [games / game_players] as DBGames
  [pieces / moves] as DBBoard
}

UI --> GameCtrl : REST JSON + Bearer JWT
UI --> AuthCtrl : REST JSON
UI --> AdminCtrl : REST JSON

AuthCtrl --> AuthMW
GameCtrl --> AuthMW
GameCtrl --> RoleMW
AdminCtrl --> AuthMW
AdminCtrl --> RoleMW

GameCtrl --> Validator
Validator --> Engine
Engine --> TurnMgr

AuthCtrl --> DBUsers
GameCtrl --> DBGames
GameCtrl --> DBBoard
AdminCtrl --> DBUsers
AdminCtrl --> DBGames
@enduml