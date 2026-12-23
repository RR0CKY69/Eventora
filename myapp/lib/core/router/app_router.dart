import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/clubs/screens/clubs_screen.dart';
import '../../features/events/screens/discover_screen.dart';
import '../../features/events/screens/event_details_screen.dart';
import '../../features/events/screens/events_screen.dart';
import '../../features/home/screens/home_shell.dart';
import '../../features/organizer/screens/analytics_screen.dart';
import '../../features/organizer/screens/attendees_screen.dart';
import '../../features/organizer/screens/checkin_screen.dart';
import '../../features/organizer/screens/dashboard_screen.dart';
import '../../features/organizer/screens/event_form_screen.dart';
import '../../features/organizer/screens/my_events_screen.dart';
import '../../features/organizer/screens/organizer_shell.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/saved/screens/saved_screen.dart';
import '../../features/tickets/screens/tickets_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/discover',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final onAuthPage = location == '/login' ||
          location == '/register' ||
          location == '/onboarding';
      final onboardingSeen =
          ref.read(sharedPreferencesProvider).getBool('onboarding_seen') ??
              false;

      if (!auth.isAuthenticated) {
        if (!onboardingSeen && location != '/onboarding') return '/onboarding';
        if (onboardingSeen && !onAuthPage) return '/login';
        return null;
      }

      if (onAuthPage) return '/discover';
      if (location.startsWith('/organizer') &&
          !(auth.user?.isOrganizer ?? false)) {
        return '/discover';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/', redirect: (context, state) => '/discover'),
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/discover',
            builder: (context, state) => const DiscoverScreen(),
          ),
          GoRoute(
            path: '/events',
            builder: (context, state) => const EventsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => EventDetailsScreen(
                  eventId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/tickets',
            builder: (context, state) => const TicketsScreen(),
          ),
          GoRoute(
            path: '/clubs',
            builder: (context, state) => const ClubsScreen(),
          ),
          GoRoute(
            path: '/saved',
            builder: (context, state) => const SavedScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => OrganizerShell(child: child),
        routes: [
          GoRoute(
            path: '/organizer',
            redirect: (context, state) => '/organizer/dashboard',
          ),
          GoRoute(
            path: '/organizer/dashboard',
            builder: (context, state) => const OrganizerDashboardScreen(),
          ),
          GoRoute(
            path: '/organizer/events',
            builder: (context, state) => const MyEventsScreen(),
          ),
          GoRoute(
            path: '/organizer/events/new',
            builder: (context, state) => const EventFormScreen(),
          ),
          GoRoute(
            path: '/organizer/events/:id/edit',
            builder: (context, state) =>
                EventFormScreen(eventId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/organizer/events/:id/attendees',
            builder: (context, state) => AttendeesScreen(
              eventId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/organizer/checkin',
            builder: (context, state) => const CheckInScreen(),
          ),
          GoRoute(
            path: '/organizer/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
        ],
      ),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
  }
}
