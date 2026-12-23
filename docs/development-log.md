# Development log

## Session: mobile application development

### Phase 1 - Audit
- Inspected the repo (Flutter client `myapp/`, Dart API `server/`, Neon
  PostgreSQL), routing, Riverpod providers, auth, repositories and tests.
- Toolchain: Flutter 3.50.3, Dart 3.14.3, Android SDK 36, JDK 17.

### Phase 2 - Mobile foundation
- Application id / namespace changed to `com.eventora.app` (Android) and the
  iOS bundle id updated to match; `MainActivity` moved to
  `com/eventora/app`.
- Eventora launcher icon generated for Android (incl. adaptive) and iOS from
  `assets/branding/icon.png` (drawn by `tool/generate_brand_assets.dart`).
- Native splash screen configured for Android (incl. Android 12) and iOS.
- Android network security config: cleartext HTTP only for local dev hosts.
- iOS: camera permission text, ATS local networking.

### Phase 3 - Authentication
- Three-page onboarding carousel with skip/next/get started and persisted
  completion.
- JWT moved to `flutter_secure_storage` on Android/iOS (keystore-backed);
  web keeps `SharedPreferences`. Session is restored before the app starts.
- Login/register keep existing validation, loading and error states.

### Phase 4-7 - Student experience
- Existing discover/events/details/clubs/saved/profile screens kept.
- Event sorting (date / popularity) on the events list.
- Tickets: upcoming/past/all filters, event poster thumbnail, QR, status.
- Event details: share action added.

### Phase 8 - Camera QR scanning
- `mobile_scanner` integrated in organizer check-in: camera preview, QR-only,
  torch toggle, permission/error handling, duplicate-scan guard, manual entry.
- Backend remains the source of truth for ticket validation.

### Phase 9-11 - Organizer, profile, notifications
- Organizer dashboard/event management/attendees/analytics already in place;
  mobile navigation verified.
- Notification seam added (`NotificationService`, no-op) - FCM not configured.

### Phase 12 - Networking
- Platform-aware API base URL (10.0.2.2 on the Android emulator, localhost
  elsewhere, `--dart-define=API_URL` override for devices/production).
- 15 s request timeout, friendly network errors, single retry for GET.

### Phase 15 - Quality
- Fixed all RenderFlex overflows found by tests at 320-414 px widths.
- Added model unit tests, login validation tests, multi-size shell tests.
- Integration tests were dropped: the `integration_test` plugin breaks Android
  release builds and no emulator exists on the machine (documented in
  `docs/testing.md`).

### Phase 16 - Release
- Debug APK, release APK and AAB built with the Android toolchain
  (`app-debug.apk`, `app-release.apk`, `app-release.aab`).
- Fixed build blockers along the way: removed the old flutter_native_splash
  plugin (its Android module lacks a namespace on modern AGP; the splash assets
  were already generated), disabled Kotlin incremental compilation to avoid
  Windows cache locks, and used `--no-pub` because Windows Developer Mode is
  off (symlink support).
- Release signing still uses the debug key - documented in `docs/mobile.md`.
- iOS is configured but requires macOS/Xcode to build.

### Phase 17 - Documentation & Git
- README, `docs/mobile.md`, `docs/testing.md`, `db/README.md` updated.

## Session: mobile & web UX correction sprint

- **Safe areas**: both shells now wrap their content in `SafeArea` (top inset
  respected, bottom handled by the navigation bar's own safe area); verified by
  a test that asserts the dashboard heading starts below a 24 px status bar
  inset.
- **Back navigation**: new `BackGuard` (PopScope-based, Android only - iOS
  keeps swipe-back, web keeps browser history): nested screens return to the
  shell home, secondary tabs return to Home, and Home shows
  "Press back again to exit Eventora." with double-press exit. The event form
  asks before discarding unsaved changes.
- **Role separation**: the router now redirects organizers away from the
  student area (and students away from `/organizer`); login/restart lands on
  the role's home (`/organizer/dashboard` for organizers). The cached identity
  is refreshed from `GET /auth/me` at startup so routing follows the backend
  role. Removed the "Switch to Student" control from the organizer sidebar.
- **Organizer navigation**: added an Attendees index screen and sidebar item;
  the organizer mobile shell got a slim top bar with the account menu.
- **Registration roles**: Student/Organizer selection cards; the backend
  accepts only `student` or `organizer` (admin rejected) and the organizer role
  is applied to the new account.
- **Profile management**: `PATCH /auth/me` (name/avatar_url only, role and
  identity fields rejected, own account only); the avatar menu now offers
  View/Edit profile, Account settings and Sign out; the profile page has an
  Edit profile action with validation, loading and error states, and updates
  propagate to every header.
- **Tests**: 33 Flutter tests (role routing, back navigation, double-back exit,
  form discard, registration roles, profile edit, safe areas, small screens).

## Session: account, registration and data integrity fixes

Root causes found by inspecting the real API/db/code (not only the UI):

- **Cross-account stale data (critical)**: user-scoped Riverpod providers
  (tickets, favorites, followed clubs, organizer events, attendees) cached the
  previous account's data after login/logout because they never depended on the
  session. They now watch the auth token and rebuild on every session change.
- **Organizer ownership**: `/events/mine` returned the whole club's events and
  the backend authorized management by club. Both now use the authenticated
  creator (`created_by`) - verified live: organizer B gets 403 on A's event,
  and A sees only their own.
- **Organizer event creation**: self-registered organizers had no club, so
  creating an event failed. The event form now has a club selector.
- **Profile update**: the deployed endpoint works (PATCH 200 verified in
  production); the client now shows specific messages for 401/404 and
  re-confirms the identity from the backend after login/registration.
- **Avatar menu**: the avatar in the mobile discover header was not
  interactive. `ProfileMenu` now opens the dropdown on desktop and an account
  bottom sheet on mobile.
- **Organizer workspace**: new organizers get a welcome empty state; the
  organizer profile no longer shows student tickets/RSVP history.
- **Registered badge on event cards** now reflects a real RSVP for the current
  user and only for that event.
- **Production probe** confirmed: organizer registration returns
  `role=organizer`, profile update works, role escalation is rejected (400).
  One clearly-labelled test event (`PRODTEST EVENT - safe to delete`) remains in
  production because the old ownership rule blocked its creator from deleting
  it; it can be removed after this fix is deployed.
- **Tests**: 38 Flutter tests (added regression tests for zero-ticket new
  students, event-specific registered state, organizer empty dashboard, avatar
  sheet, profile error messaging).

