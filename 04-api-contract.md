# Monster Mayhem — REST API Contract

The server is the single source of truth. Clients talk to the server only through this REST API.
All endpoints return `application/json`. Protected endpoints require:
`Authorization: Bearer <access_token>`

Clients get game updates by polling `GET /api/games/{id}` (no WebSockets required).

## 1. Authentication & Users

| Method | Endpoint | Access | Description |
|---|---|---|---|
| `POST` | `/api/auth/register` | Public | Register a new user. Role defaults to `FREE`. Creates a `statistics` row. |
| `POST` | `/api/auth/login` | Public | Authenticate. Returns `accessToken` (JWT) and `refreshToken`. |
| `POST` | `/api/auth/refresh` | Refresh Token | Exchange a valid refresh token for a new access token. |
| `POST` | `/api/auth/logout` | Any Auth | Revoke the stored refresh token. |
| `GET` | `/api/users/me/stats` | Any Auth | View the logged-in user's statistics. |
| `GET` | `/api/leaderboard` | Any Auth | Leaderboard ranked by wins, then win rate. |

### POST `/api/auth/register`
```json
{
  "username": "player1",
  "email": "player1@example.com",
  "password": "secretpassword"
}