# Eventora - testing guide

## Automated tests

```powershell
# Flutter unit + widget tests
cd myapp
flutter analyze
flutter test

# Backend
cd server
dart analyze
dart test
```

### What is covered

| File | Covers |
| --- | --- |
| `myapp/test/models_test.dart` | JSON parsing for Event, Ticket, User; capacity/waitlist/checked-in states |
| `myapp/test/widget_test.dart` | Date formatting, ErrorState retry |
| `myapp/test/auth_login_test.dart` | Logged-out routing to login, email/password validation |
| `myapp/test/shell_test.dart` | Student/organizer shells at phone and desktop sizes; no overflows at 320/360/414 px |
| `myapp/test/organizer_dashboard_test.dart` | Organizer dashboard renders |
| `server/test/api_test.dart` | UUID validation, DateTime JSON serialization |

## Integration tests

Device-level integration tests are not included in this project: the
`integration_test` plugin gets registered in Android release builds but is not
packaged, which breaks `flutter build apk --release`, and no Android emulator is
available on the development machine to run them. The end-to-end flows are
covered by the widget tests above plus the manual QA checklist below. If you
want them later, re-add `integration_test` (as a dev dependency) and write the
flows under `myapp/integration_test/`, then run:

```powershell
cd myapp
flutter test integration_test -d <device-id> --dart-define=API_URL=http://10.0.2.2:8080
```

## Manual QA checklist

- Register a new student, log in, kill and reopen the app (session persists).
- Discover: search, category filter, sort, favorite/unfavorite.
- Event details: RSVP, cancel, save, share.
- Tickets: upcoming/past filters, QR renders, checked-in badge.
- Clubs: follow/unfollow persists after restart.
- Organizer: create, edit, delete an event; attendee list; scan a QR code and
  confirm check-in; verify the attendance stats update.
- Student cannot open `/organizer/...` routes or call organizer endpoints.
- Web build still works: `flutter run -d chrome --web-port=3000`.
