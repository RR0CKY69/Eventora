# Eventora - mobile setup, API configuration and release guide

Everything you need to run Eventora on Android/iOS, point it at the API and
produce installable builds.

## 1. Prerequisites

- Flutter 3.50+ (Dart 3.14+) - `flutter doctor` should show the Android toolchain
  as available.
- Android Studio with an emulator (or a physical Android phone with USB
  debugging).
- For iOS: macOS with Xcode (not possible on Windows).

## 2. API configuration

The client resolves its API base URL in `lib/core/api/api_client.dart`:

| Target | URL used |
| --- | --- |
| Android emulator (debug) | `http://10.0.2.2:8080` (host machine) |
| iOS simulator / web / desktop (debug) | `http://localhost:8080` |
| Release builds without a define | `https://eventora-api-lake.vercel.app` (public HTTPS API) |
| Physical phone (development) | pass your computer's LAN IP, e.g. `--dart-define=API_URL=http://192.168.1.20:8080` |
| Any custom environment | `--dart-define=API_URL=https://your-api.example.com` |

`--dart-define` always wins. Never put database credentials in the client - the
app only talks to the REST API.

Android cleartext HTTP is only allowed for `10.0.2.2`, `localhost` and
`127.0.0.1` (see `android/app/src/main/res/xml/network_security_config.xml`).
For a physical device add your LAN IP there, or use HTTPS.

## 3. Running on Android

```powershell
cd myapp
flutter pub get
flutter run                       # emulator/device
flutter run --dart-define=API_URL=http://192.168.1.20:8080   # physical phone
```

The backend must be reachable from the phone: start it with
`dart run bin/server.dart` in `server/` and make sure Windows Firewall allows
port 8080.

## 4. Running on iOS

Prepared in the project (`com.eventora.app` bundle id, camera permission text,
ATS local networking), but it can only be built on macOS:

```bash
cd myapp
flutter pub get
flutter run -d ios          # simulator / device
```

Open `ios/Runner.xcworkspace` in Xcode to set your signing team.

## 5. Building the Android app

```powershell
# Debug APK (installable immediately)
flutter build apk --debug
# -> build\app\outputs\flutter-apk\app-debug.apk

# Release APK
flutter build apk --release
# -> build\app\outputs\flutter-apk\app-release.apk

# Google Play bundle
flutter build appbundle --release
# -> build\app\outputs\bundle\release\app-release.aab
```

> **Windows note:** Flutter wants to create desktop plugin symlinks, which
> needs Developer Mode (`start ms-settings:developers`) or admin rights. If
> that is unavailable, after a successful dependency resolution run the build
> with `--no-pub`: `flutter build apk --debug --no-pub`.

Install on a connected phone:

```powershell
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

### Release signing

The release build currently uses the debug signing key (the Flutter template
default), so it installs and runs but **is not Play-Store ready**. To create a
proper signing key:

```powershell
keytool -genkey -v -keystore $env:USERPROFILE\eventora-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then add `android/key.properties` (gitignored!) with the keystore path,
password, alias and key password, and wire it into
`android/app/build.gradle.kts`. Never commit the keystore or passwords.

## 6. QR scanner

Organizers can check in attendees from **Organizer -> Check-in**:

- Camera scanning via `mobile_scanner` (QR codes only).
- Flashlight toggle, permission handling and manual code entry fallback.
- The scanned code is validated by the backend (`POST /events/:id/checkin`);
  the client never decides whether a ticket is valid.

Android camera permission is declared by the plugin; iOS has
`NSCameraUsageDescription` in `Info.plist`.

## 7. Secure token storage

On Android/iOS the JWT is stored in the platform keystore through
`flutter_secure_storage`. On web (demo target) it falls back to
`SharedPreferences` (`localStorage`), because a browser has no secure keystore.
The session is restored on launch and cleared on logout.

## 8. Notifications

Push notifications are **not** implemented: no Firebase/FCM project has been
configured. `lib/core/notifications/notification_service.dart` defines the
seam (a no-op implementation for now) so FCM or local reminders can be added
later without touching feature code.
