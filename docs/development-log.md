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
