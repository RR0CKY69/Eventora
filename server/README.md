# Eventora API

Dart shelf server for Eventora, backed by PostgreSQL (Neon).

## Run

```powershell
# 1. Configure (copy the template and fill in your values)
copy .env.example .env

# 2. Start
dart pub get
dart run bin/server.dart
```

Listens on `http://localhost:8080` (override with `PORT`). Health check: `GET /health`.

## Environment variables

| Variable | Required | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | yes | Neon PostgreSQL connection string |
| `JWT_SECRET` | yes | Secret used to sign authentication tokens |
| `PORT` | no | HTTP port (default `8080`) |
| `APP_ENV` | no | Environment label, exposed by `/health` |
| `FRONTEND_URL` | no | Frontend origin used for CORS when the list below is empty |
| `CORS_ALLOWED_ORIGINS` | no | Comma-separated allowed origins (`*` allows all) |

The server refuses to start with a clear error when `DATABASE_URL` or
`JWT_SECRET` is missing. Secrets are never logged.

## Structure

```
bin/server.dart          entry point and router wiring
lib/src/config.dart      environment configuration
lib/src/db.dart          PostgreSQL pool
lib/src/api.dart         JSON helpers and errors
lib/src/middleware/      auth (JWT), CORS, error handling
lib/src/routes/          auth, clubs, events endpoints
```

See the root `README.md` for the API overview and the database setup.
