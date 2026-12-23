import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../../events/models/event.dart';
import '../data/organizer_repository.dart';
import '../models/attendee.dart';

final organizerRepositoryProvider = Provider<OrganizerRepository>(
  (ref) => OrganizerRepository(ref.watch(apiClientProvider)),
);

final organizerEventsProvider = FutureProvider<List<Event>>((ref) {
  // Rebuild whenever the session changes so events never leak between accounts.
  ref.watch(authControllerProvider.select((state) => state.token));
  return ref.watch(organizerRepositoryProvider).myEvents();
});

final attendeesProvider = FutureProvider.family<List<Attendee>, String>(
  (ref, eventId) {
    ref.watch(authControllerProvider.select((state) => state.token));
    return ref.watch(organizerRepositoryProvider).attendees(eventId);
  },
);

class OrganizerStats {
  const OrganizerStats({
    required this.totalEvents,
    required this.totalRegistrations,
    required this.checkedIn,
    required this.attendanceRate,
  });

  static const empty = OrganizerStats(
    totalEvents: 0,
    totalRegistrations: 0,
    checkedIn: 0,
    attendanceRate: 0,
  );

  final int totalEvents;
  final int totalRegistrations;
  final int checkedIn;
  final double attendanceRate;
}

final organizerStatsProvider = Provider<OrganizerStats>((ref) {
  final events = ref.watch(organizerEventsProvider).value;
  if (events == null || events.isEmpty) return OrganizerStats.empty;

  final registrations =
      events.fold<int>(0, (sum, event) => sum + event.goingCount);
  final checkedIn =
      events.fold<int>(0, (sum, event) => sum + event.checkedInCount);

  return OrganizerStats(
    totalEvents: events.length,
    totalRegistrations: registrations,
    checkedIn: checkedIn,
    attendanceRate:
        registrations == 0 ? 0 : checkedIn / registrations,
  );
});
