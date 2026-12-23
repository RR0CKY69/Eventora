# Eventora - architecture

This document describes how the application is put together after the
Sprint 1-2 foundation.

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
users * ──── * events   (favorites)
users * ──── * clubs   (club_follows)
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
| GET | `/auth/me/favorites` | logged in | My saved events |
| GET | `/auth/me/clubs` | logged in | Clubs I follow |
| GET | `/clubs` | public | List clubs (event + follower counts) |
| GET | `/clubs/:id` | public | Club details |
| POST | `/clubs/:id/follow` | logged in | Follow a club |
| DELETE | `/clubs/:id/follow` | logged in | Unfollow a club |
| GET | `/events` | public | List events (`?search=&category=&club_id=`) |
| GET | `/events/:id` | public | Event details |
| GET | `/events/mine` | organizer/admin | My club's events incl. counts |
| POST | `/events` | organizer/admin | Create an event |
| PUT | `/events/:id` | organizer/admin | Edit an event |
| DELETE | `/events/:id` | organizer/admin | Delete an event |
| GET | `/events/:id/attendees` | organizer/admin | Attendee list |
| POST | `/events/:id/rsvp` | logged in | Get a ticket (waitlist when full) |
| DELETE | `/events/:id/rsvp` | logged in | Cancel a ticket |
| POST | `/events/:id/checkin` | organizer/admin | Validate a ticket QR code |
| PUT | `/events/:id/favorite` | logged in | Save an event |
| DELETE | `/events/:id/favorite` | logged in | Remove a saved event |

## Client structure

```
lib/
├── main.dart               # loads SharedPreferences, starts ProviderScope
├── app.dart                # MaterialApp.router
├── core/
│   ├── api/                # ApiClient + ApiException
│   ├── router/             # go_router with auth + role redirects
│   ├── storage/            # TokenStorage (secure storage on mobile)
│   ├── notifications/      # NotificationService seam (no-op until FCM)
│   ├── theme/              # app_colors, app_typography, app_theme, category_style
│   ├── utils/              # date formatting
│   └── widgets/            # design system: event_card, event_grid, event_cover,
│                           # category_chip, status_badge, section_header,
│                           # search_field, stat_card, empty/error/loading states,
│                           # app_shell (sidebar, top bar, mobile nav)
└── features/
    ├── auth/               # models, repository, providers, onboarding/login/register
    ├── events/             # event + ticket models, repository, providers,
    │                       # discover, events list and event details screens
    ├── tickets/            # tickets screen + digital ticket card (QR)
    ├── clubs/              # club model, repository, providers, clubs screen
    ├── saved/              # saved (favorite) events screen
    ├── profile/            # profile screen
    └── organizer/          # shell, dashboard, my events, event form,
                            # attendees, check-in, analytics
```

## Responsive strategy

- `HomeShell` / `OrganizerShell` switch at 1080 px: dark sidebar + top bar on
  wide screens, bottom navigation on phones (organizer "Create" is a raised
  action in the middle).
- Discover switches to a two-column layout with a right rail at 1280 px.
- `EventGrid` and card grids compute their column count from the available
  width (1 / 2 / 3-4 columns).
- Forms stack their action buttons on narrow screens.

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
- The JWT is kept in the platform keystore on Android/iOS (flutter_secure_storage);
  the web demo falls back to SharedPreferences.
- `.env` holds local secrets and is gitignored; `.env.example` documents the keys.
- The API validates UUIDs before they reach SQL and uses named parameters.
- Organizers can only manage events of their own club; admins manage all.
- CORS is restricted by `CORS_ALLOWED_ORIGINS` (open when unset).
- Android only permits cleartext HTTP for local development hosts; production
  traffic must use HTTPS.

## Design decisions

- **One Flutter codebase for web and mobile** - same widgets, responsive shell.
- **Dart everywhere** - client, API server and tests share one language.
- **Neon PostgreSQL** - serverless Postgres with SSL.
- **Package identifiers kept stable** (`campus_connect`,
  `campus_connect_server`) while the product is branded Eventora.
- **No mock data** - every screen reads from the real API through Riverpod.
