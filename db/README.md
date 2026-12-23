# Database

PostgreSQL schema and demo data for Eventora, hosted on [Neon](https://neon.tech).

## Setup

1. Create a project on Neon and copy its connection string.
2. Put it in `server/.env` as `DATABASE_URL=postgresql://...`.
3. Apply the schema and demo data (from the repo root, PowerShell):

```powershell
psql $env:DATABASE_URL -f db/schema.sql
psql $env:DATABASE_URL -f db/seed.sql
```

If `psql` is not installed, use the Neon SQL editor in the dashboard and paste the contents of each file.

## Demo accounts (after seeding)

| Email | Password | Role |
| --- | --- | --- |
| admin@campus.edu | password123 | admin |
| organizer@campus.edu | password123 | organizer (ACM) |
| student@campus.edu | password123 | student |

## Tables

- `users` - accounts and roles (student / organizer / admin)
- `clubs` - student clubs
- `events` - events published by clubs
- `rsvps` - tickets: going / waitlist / cancelled + QR token + check-in time
- `favorites` - events saved by a student
- `club_follows` - clubs followed by a student
