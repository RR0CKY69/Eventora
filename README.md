# Eventora

**Discover Events. Connect People. Create Experiences.**

Eventora is a university campus event management system built with Flutter and
Dart. It ships as a single Flutter codebase that runs both as a mobile app and
as a web app, backed by a Dart API server and a PostgreSQL database hosted on
Neon.

> University project for the **Web & Mobile Applications** subject.

## Problem statement

Campus life happens in dozens of disconnected places: posters on walls, club
group chats, mailing lists and word of mouth. Students miss events they would
have loved, and clubs have no simple way to publish events, see who is coming
and track who actually showed up. Eventora brings discovery, ticketing and
attendance into one system.

## Objectives

- Give students one place to discover, search and RSVP to campus events.
- Give clubs and organizers a simple way to publish events and measure interest.
- Provide QR-based tickets and check-in so attendance is reliable.
- Demonstrate a production-style full-stack app: Flutter (mobile + web),
  a Dart REST API, JWT authentication and a relational database.

## Main features

- Email/password authentication with JWT and role-based access
  (student / organizer / admin)
- Event discovery: upcoming events with club, date, location and capacity
- Event details and RSVP ("going", automatic waitlist when an event is full)
- Personal tickets with a unique QR token per RSVP
- Check-in endpoint that validates a ticket code for an event
- Club directory
- Responsive UI: bottom navigation on mobile, navigation rail on wide screens
  (the same code running as web and mobile)

## User roles

| Role | Capabilities |
| --- | --- |
| Student | Browse events, RSVP/cancel, view tickets |
| Organizer | Everything a student can do, plus create/manage events and check in attendees (for their club) |
| Admin | Full access across clubs and events |

## Technology stack

| Layer | Technology |
| --- | --- |
| Client (mobile + web) | Flutter 3.50, Dart 3.14, Riverpod 3, go_router, http |
| API server | Dart, shelf + shelf_router, JWT (dart_jsonwebtoken), bcrypt |
| Database | PostgreSQL on [Neon](https://neon.tech) |
| Tooling | flutter_test, dart test, flutter_lints, lints |

## Architecture

```
┌─────────────────────────────┐
│ Flutter client              │
│ (Android/iOS + web)         │
│ Riverpod · go_router · http │
└──────────────┬──────────────┘
               │ REST/JSON (JWT bearer token)
┌──────────────▼──────────────┐
│ Dart API server (shelf)     │
│ auth · events · clubs ·     │
│ RSVP · check-in             │
└──────────────┬──────────────┘
               │ SQL (pooled connection, SSL)
┌──────────────▼──────────────┐
│ PostgreSQL (Neon)           │
│ users · clubs · events ·    │
│ rsvps · favorites · follows │
└─────────────────────────────┘
```

More detail (data model, endpoints, request flow) is in
[`docs/architecture.md`](docs/architecture.md).

## Folder structure

```text
Eventora/
├── myapp/                  # Flutter client (package: campus_connect)
│   ├── lib/
│   │   ├── core/           # api client, router, theme, widgets
│   │   └── features/       # auth, events, home (screens · providers · models)
│   ├── android/  web/  test/
│   └── pubspec.yaml
├── server/                 # Dart API (package: campus_connect_server)
│   ├── bin/server.dart
│   ├── lib/src/            # config, db, middleware, routes
│   ├── test/
│   ├── .env.example        # template - copy to .env
│   └── pubspec.yaml
├── db/                     # schema.sql, seed.sql, README
├── docs/                   # architecture notes
├── .gitignore
└── README.md
```

> The Flutter folder is currently named `myapp/` (the package inside is
> `campus_connect`); it is meant to be renamed to `app/` once no process is
> locking it.

## Prerequisites

- Flutter 3.50+ (Dart 3.14+)
- A Neon account (free tier is enough)
- Optional: `psql` client, or use the SQL editor in the Neon dashboard
- Android Studio / emulator or a physical device for the mobile build

## Local installation

```powershell
git clone https://github.com/RR0CKY69/Eventora.git
cd Eventora
```

### 1. Neon database configuration

1. Create a project on [Neon](https://neon.tech) and open its dashboard.
2. Copy the connection string (Connect → Connection string). It looks like:

   ```text
   postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require
   ```

3. Apply the schema and demo data (from the repository root):

   ```powershell
   psql $env:DATABASE_URL -f db/schema.sql
   psql $env:DATABASE_URL -f db/seed.sql
   ```

   Or paste `db/schema.sql` and then `db/seed.sql` into the Neon SQL editor.

See [`db/README.md`](db/README.md) for the seeded demo accounts.

### 2. Backend configuration and startup

```powershell
cd server
copy .env.example .env
```

Edit `server/.env` and fill in:

```env
DATABASE_URL=postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require
JWT_SECRET=<a long random string>
```

Then run:

```powershell
dart pub get
dart run bin/server.dart
```

The API listens on `http://localhost:8080`. Health check: `GET /health`.

### 3. Flutter startup

```powershell
cd myapp
flutter pub get

# Web
flutter run -d chrome --web-port=3000

# Mobile (emulator or device)
flutter run
```

When running on the Android emulator, the host machine is reachable at
`10.0.2.2`:

```powershell
flutter run --dart-define=API_URL=http://10.0.2.2:8080
```

> `--web-port=3000` keeps the web origin aligned with the default
> `CORS_ALLOWED_ORIGINS`. Alternatively set `CORS_ALLOWED_ORIGINS=*` in
> `server/.env` during development.

## Test commands

```powershell
# Backend
cd server
dart analyze
dart test

# Flutter
cd myapp
flutter analyze
flutter test
flutter build web
```

## GitHub repository

- Repository: https://github.com/RR0CKY69/Eventora
- Default branch: `main`

## Roadmap

- [x] Sprint 1 - foundation: auth, events, RSVP/tickets, responsive shell
- [ ] Sprint 2 - organizer dashboard (create/edit events) on web
- [ ] Sprint 3 - QR tickets (mobile) + check-in scanner (web)
- [ ] Sprint 4 - clubs, favorites, analytics, notifications
- [ ] Sprint 5 - tests, report and demo polish
