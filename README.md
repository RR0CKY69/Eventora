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
and track who actually showed up. Eventora brings discovery, ticketing,
club communities and attendance into one system.

## Objectives

- Give students one place to discover, search, save and RSVP to campus events.
- Give clubs and organizers a dashboard to publish events and measure interest.
- Provide QR-based tickets and check-in so attendance is reliable.
- Demonstrate a production-style full-stack app: Flutter (mobile + web),
  a Dart REST API, JWT authentication and a relational database.

## Main features

**Students**

- Email/password authentication with JWT and persistent sessions
- Discover feed: hero banner, category filters, featured events, upcoming list
- Event details with capacity/availability, RSVP (waitlist when full), cancel
- Digital QR tickets with check-in status
- Clubs directory with follow/unfollow and upcoming club events
- Saved (favorite) events
- Profile with activity summary, account info and logout

**Organizers**

- Organizer dashboard: events, registrations, checked-in and attendance rate
- Create / edit / delete events (with confirmation)
- Attendee list per event
- QR check-in by ticket code
- Per-event attendance analytics

**Design**

- Responsive: sidebar on desktop, bottom navigation on phones (with a raised
  Create action for organizers), navigation rail-free mobile-first screens
- Reusable design system (colors, typography, cards, chips, badges, skeletons)
- Subtle motion: card hover lifts, favorite pop, page transitions, skeletons

**Mobile (Android / iOS)**

- Native app identity: Eventora launcher icon (adaptive Android icon), brand
  splash screen, `com.eventora.app` application/bundle id
- Secure JWT storage in the platform keystore (web keeps `SharedPreferences`)
- Camera-based QR check-in for organizers (mobile_scanner) with torch and
  manual code fallback
- Share-event action, onboarding carousel and phone-optimised navigation

## User roles

| Role | Capabilities |
| --- | --- |
| Student | Browse events, save favorites, RSVP/cancel, view tickets, follow clubs |
| Organizer | Everything a student can do, plus manage events of their club, view attendees and check in tickets |
| Admin | Full access across clubs and events |

## Technology stack

| Layer | Technology |
| --- | --- |
| Client (mobile + web) | Flutter 3.50, Dart 3.14, Riverpod 3, go_router, http, qr_flutter, mobile_scanner, flutter_secure_storage, share_plus |
| API server | Dart, shelf + shelf_router, JWT (dart_jsonwebtoken), bcrypt |
| Database | PostgreSQL on [Neon](https://neon.tech) |
| Tooling | flutter_test, dart test, flutter_lints, lints |

## Architecture

```
┌──────────────────────────────┐
│ Flutter client               │
│ Android/iOS + web            │
│ Riverpod · go_router · http  │
└───────────────┬──────────────┘
                │ REST/JSON + JWT bearer token
┌───────────────▼──────────────┐
│ Dart API server (shelf)      │
│ auth · events · clubs ·     │
│ RSVP · favorites · check-in │
└───────────────┬──────────────┘
                │ SQL (pooled, SSL)
┌───────────────▼──────────────┐
│ PostgreSQL (Neon)            │
│ users · clubs · events ·    │
│ rsvps · favorites · follows │
└──────────────────────────────┘
```

More detail in [`docs/architecture.md`](docs/architecture.md).

## Folder structure

```text
Eventora/
├── myapp/                  # Flutter client (package: campus_connect)
│   ├── lib/
│   │   ├── core/           # api · router · theme · utils · widgets (design system)
│   │   └── features/       # auth · events · tickets · clubs · saved · profile · organizer
│   ├── android/  web/  test/
│   └── pubspec.yaml
├── server/                 # Dart API (package: campus_connect_server)
│   ├── bin/server.dart
│   ├── lib/src/            # config · db · middleware · routes
│   ├── test/
│   ├── .env.example        # template - copy to .env
│   └── pubspec.yaml
├── db/                     # schema.sql · seed.sql · README
├── docs/                   # architecture notes
├── .gitignore
└── README.md
```

> The Flutter folder is currently named `myapp/` (the package inside is
> `campus_connect`); it is meant to be renamed to `app/` once no process locks
> it on Windows.

## Prerequisites

- Flutter 3.50+ (Dart 3.14+)
- A Neon account (free tier is enough)
- Optional: `psql` client, or use the SQL editor in the Neon dashboard
- Android Studio / emulator or a device for the mobile build

## Local installation

```powershell
git clone https://github.com/RR0CKY69/Eventora.git
cd Eventora
```

### 1. Neon database configuration

1. Create a project on [Neon](https://neon.tech) and open its dashboard.
2. Copy the connection string (Connect → Connection string):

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

Fill in `server/.env`:

```env
DATABASE_URL=postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require
JWT_SECRET=<a long random string>
```

Then:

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

Android emulator (host machine is `10.0.2.2`):

```powershell
flutter run --dart-define=API_URL=http://10.0.2.2:8080
```

> `--web-port=3000` keeps the web origin aligned with the default
> `CORS_ALLOWED_ORIGINS`. Alternatively set `CORS_ALLOWED_ORIGINS=*` in
> `server/.env` during development.

### 4. Mobile (Android / iOS)

The app is mobile-ready: adaptive icon, splash, secure storage, camera scanner
and a `com.eventora.app` application id.

```powershell
flutter run        # Android emulator/device (API defaults to 10.0.2.2)
```

Full guide (emulator setup, physical phone, API URLs, APK/AAB builds, signing,
iOS preparation, QR scanner): see [`docs/mobile.md`](docs/mobile.md).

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

See [`docs/testing.md`](docs/testing.md) for what the tests cover, integration
tests on a device, and the manual QA checklist.

## Deployment

- **Vercel (web + API)**: [`docs/deployment-vercel.md`](docs/deployment-vercel.md)
- **Mobile (Android/iOS)**: [`docs/mobile.md`](docs/mobile.md)

## GitHub repository

- Repository: https://github.com/RR0CKY69/Eventora
- Default branch: `main`

## Roadmap

- [x] Sprint 1 - foundation: auth, events, RSVP/tickets, responsive shell
- [x] Sprint 2 - organizer dashboard, event CRUD, favorites, club follows,
      full Eventora UI redesign (web + mobile)
- [x] Sprint 3 - mobile foundation: Android/iOS config, branding, secure
      storage, onboarding, camera QR check-in, share, ticket filters
- [ ] Sprint 4 - push notifications, club pages with members, event comments,
      richer search
- [ ] Sprint 5 - tests, report and demo polish
