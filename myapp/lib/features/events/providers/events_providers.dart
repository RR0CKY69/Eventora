import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/events_repository.dart';
import '../models/event.dart';
import '../models/ticket.dart';

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => EventsRepository(ref.watch(apiClientProvider)),
);

final eventsProvider = FutureProvider<List<Event>>(
  (ref) => ref.watch(eventsRepositoryProvider).list(),
);

final eventDetailsProvider = FutureProvider.family<Event, String>(
  (ref, id) => ref.watch(eventsRepositoryProvider).byId(id),
);

final ticketsProvider = FutureProvider<List<Ticket>>(
  (ref) => ref.watch(eventsRepositoryProvider).myTickets(),
);
