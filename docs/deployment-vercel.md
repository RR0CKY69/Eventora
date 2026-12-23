# Eventora - deploying the whole platform on Vercel

Both the Flutter web frontend **and** the Dart Shelf backend run on Vercel.
Neon PostgreSQL stays as the database. No other hosting provider is needed.

```
Vercel project "eventora-web"      Vercel project "eventora-api"
 Flutter web (static)               Dart Shelf server (Container Function)
        │                                   │
        └────────── HTTPS ──────────────────►┘
                                            │ SQL (SSL)
                                        Neon PostgreSQL
```

Two Vercel projects point at the same GitHub repository, each with its own
**Root Directory**:

| Vercel project | Root Directory | Type |
| --- | --- | --- |
| `eventora-web` | `myapp` | Static Flutter web build |
| `eventora-api` | `server` | Docker container Function (`Dockerfile`) |

## 1. Prerequisites

- A Vercel account (the Container runtime is in **beta on all plans**).
- The Eventora repository connected to Vercel:
  https://github.com/RR0CKY69/Eventora
- Your Neon `DATABASE_URL` (prefer the **pooled** connection string for
  serverless functions - Neon dashboard -> Connect -> "Pooled connection").
- A long random `JWT_SECRET`.

## 2. Deploy the backend (eventora-api)

1. Vercel dashboard -> **Add New -> Project** -> import `RR0CKY69/Eventora`.
2. Set **Root Directory** to `server`.
3. Framework preset: leave it as detected - `server/vercel.json` sets
   `"framework": "container"`, so Vercel builds the `Dockerfile` and routes all
   traffic to it.
4. Add the environment variables (Production):

   | Name | Value | Notes |
   | --- | --- | --- |
   | `DATABASE_URL` | your Neon connection string | Secret - never commit |
   | `JWT_SECRET` | long random string | Secret - never commit |
   | `APP_ENV` | `production` | |
   | `PORT` | `80` | Vercel expects HTTP on 80 unless PORT is set |
   | `CORS_ALLOWED_ORIGINS` | `https://<eventora-web>.vercel.app` | Set after the frontend URL exists (or `*` while testing) |

5. **Deploy**. The first deployment builds the Dart image (a few minutes).
6. Note the deployment URL, e.g. `https://eventora-api.vercel.app`
   (Vercel chooses the real subdomain - do not assume it).
7. Verify: `GET https://<eventora-api-url>/health` returns
   `{"status":"ok","service":"eventora-api","env":"production","database":"connected"}`.

CLI alternative (same result):

```bash
npm i -g vercel
vercel login
cd server
vercel link
vercel env add DATABASE_URL production     # paste value, mark as sensitive
vercel env add JWT_SECRET production
vercel env add APP_ENV production          # production
vercel env add PORT production             # 80
vercel --prod
```

## 3. Deploy the frontend (eventora-web)

1. Vercel dashboard -> **Add New -> Project** -> import the same repository.
2. Set **Root Directory** to `myapp`.
3. Framework preset: **Other** (`myapp/vercel.json` overrides the build).
4. Environment variable:

   | Name | Value |
   | --- | --- |
   | `API_BASE_URL` | `https://<eventora-api-url>` (the backend URL from step 2) |

5. Deploy. The build script (`myapp/vercel/build.sh`) installs the Flutter SDK
   (stable), runs `flutter pub get` and
   `flutter build web --release --dart-define=API_URL=$API_BASE_URL`.
   Output directory: `build/web`.
6. Open the deployment URL and log in.

After this, update the backend's `CORS_ALLOWED_ORIGINS` to the frontend URL and
redeploy the backend (Environment Variables -> edit -> Redeploy).

## 4. How it works

- **Backend**: `server/Dockerfile` AOT-compiles the Shelf server into a minimal
  image. The server listens on `0.0.0.0:$PORT`, reads `DATABASE_URL` /
  `JWT_SECRET` from the environment, uses SSL to Neon, exposes `/health`, and
  shuts down gracefully on SIGTERM (Vercel's 30 s scale-in window).
- **Frontend**: a normal Vercel static deployment. `vercel.json` rewrites all
  unknown paths to `index.html` so a page refresh never 404s.
- **Git**: Vercel redeploys on every push to `main` for both projects, and
  creates preview deployments for pull requests.

## 5. Verification checklist

Backend (replace `<api>` with the real URL):

```powershell
$api = "https://<eventora-api-url>"
Invoke-RestMethod "$api/health"
Invoke-RestMethod "$api/events"
Invoke-RestMethod "$api/clubs"
# login (demo account from db/seed.sql)
$body = '{"email":"student@campus.edu","password":"password123"}'
$login = Invoke-RestMethod "$api/auth/login" -Method Post -ContentType 'application/json' -Body $body
$headers = @{ Authorization = "Bearer $($login.token)" }
Invoke-RestMethod "$api/auth/me" -Headers $headers
Invoke-RestMethod "$api/auth/me/rsvps" -Headers $headers
```

Frontend: open the web URL, log in with a demo account, browse events, RSVP,
open a ticket (QR), follow a club, save an event. Organizer: open the
dashboard, check in a ticket.

## 6. Troubleshooting

| Symptom | Fix |
| --- | --- |
| Backend deploy builds "Other" instead of the container | Make sure `server/vercel.json` has `"framework": "container"` and the Root Directory is `server` |
| CORS error in the browser | Set `CORS_ALLOWED_ORIGINS` to the exact frontend URL (no trailing slash) and redeploy |
| `database: unavailable` in `/health` | Check `DATABASE_URL` (pooled string, `?sslmode=require`), Neon project is active, and env var is set for Production |
| Slow first request | Vercel Functions scale to zero; cold starts take a few seconds (Neon also warms up) |
| Too many Postgres connections | Use Neon's pooled connection string |
| Frontend shows old API URL | `API_BASE_URL` is read at build time - change it and redeploy |
| High latency between API and DB | Put the Vercel project region near your Neon region (Project Settings -> Functions -> Region) |

## 7. What was verified in this repository

- The Dart server (with the DB-aware `/health`, graceful shutdown) runs
  locally and reaches Neon: `{"status":"ok","database":"connected"}`.
- The Dockerfile's compile step (`dart build cli --target bin/server.dart`)
  succeeds with Dart 3.14.
- `flutter build web` produces the static bundle used by the frontend project.

Actual deployments could not be executed from the development machine because
no Vercel account/credentials are available here - the steps above are what
you run once logged in.
