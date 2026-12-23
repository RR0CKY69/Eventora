# Eventora - architecture

This document describes how the Sprint 1 foundation is put together.

## Components

```
Flutter client (myapp/, package campus_connect)
        │  HTTP + JSON, Authorization: Bearer <JWT>
        ▼
Dart API server (server/, package campus_connect_server)
        │  SQL through a connection pool (SSL required)
        ▼
PostgreSQL (Neon)
```

## Request flow

1. The client sends credentials to `POST /auth/login`.
2. The server verifies the password (bcrypt) and signs a JWT with
   `JWT_SECRET` (12 hour expiry, claims: `sub` = user id, `role`).
3. The client stores the token locally and attaches it as a bearer token.
4. `requireAuth` middleware validates the token and optionally restricts
   routes by role.
5. Route handlers query PostgreSQL through `Db.query` and return JSON.

## Data model

```
clubs 1 ──── * events 1 ──── * rsvps * ──── 1 users
users * ──── 1 clubs (organizer's club, optional)
users * ──── * events   (favorites, club_follows)
```

| Table | Purpose |
| --- | --- |
| `users` | Accounts, password hashes, role (`student`/`organizer`/`admin`), optional club |
| `clubs` | Student clubs |
| `events` | Events published by clubs (capacity, location, times, status) |
| `rsvps` | Tickets: `going`/`waitlist`/`cancelled`, unique QR token, check-in time |
| `favorites` | Events saved by a user |
| `club_follows` | Clubs followed by a user |

## API endpoints

| Method | Path | Access | Description |
| --- | --- | --- | --- |
| GET | `/health` | public | Health check |
| POST | `/auth/register` | public | Create a student account |
| POST | `/auth/login` | public | Get a JWT |
| GET | `/auth/me` | logged in | Current user |
| GET | `/auth/me/rsvps` | logged in | My tickets |
| GET | `/clubs` | public | List clubs |
| GET | `/clubs/:id` | public | Club details |
| GET | `/events` | public | List events (`?search=&category=&club_id=`) |
| GET | `/events/:id` | public | Event details |
| POST | `/events` | organizer/admin | Create an event |
| POST | `/events/:id/rsvp` | logged in | Get a ticket (waitlist when full) |
| DELETE | `/events/:id/rsvp` | logged in | Cancel a ticket |
| POST | `/events/:id/checkin` | organizer/admin | Validate a ticket QR code |

## Client structure

```
lib/
├── main.dart               # loads SharedPreferences, starts ProviderScope
├── app.dart                # MaterialApp.router
├── core/
│   ├── api/                # ApiClient + ApiException
│   ├── router/             # go_router with auth redirects
│   ├── theme/              # Material 3 theme
│   ├── utils/              # date formatting
│   └── widgets/            # shared widgets (ErrorState)
└── features/
    ├── auth/               # models, repository, providers, login/register screens
    ├── events/             # event + ticket models, repository, providers, screens
    └── home/               # responsive shell + profile
```

## Server structure

```
server/
├── bin/server.dart         # wiring: middleware + mounted routers
└── lib/src/
    ├── config.dart         # .env configuration + validation
    ├── db.dart             # PostgreSQL pool from DATABASE_URL
    ├── api.dart            # JSON helpers, ApiException, UUID validation
    ├── middleware/         # auth (JWT), CORS, error handling
    └── routes/             # auth, clubs, events
```

## Security notes

- Passwords are stored as bcrypt hashes, never in plain text.
- `.env` holds local secrets and is gitignored; `.env.example` documents the keys.
- The API validates UUIDs before they reach SQL and uses named parameters.
- CORS is restricted by `CORS_ALLOWED_ORIGINS` (or fully open when unset).

## Design decisions

- **One Flutter codebase for web and mobile** - the same widgets, with a
  responsive shell (bottom navigation on phones, rail on wide screens).
- **Dart everywhere** - client, API server and tests share one language.
- **Neon PostgreSQL** - serverless Postgres with a generous free tier and SSL.
- **Package identifiers kept stable** (`campus_connect`,
  `campus_connect_server`) while the product is branded Eventora.
