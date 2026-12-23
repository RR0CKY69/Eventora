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

final ticketsProvider = FutureProvider<List<Ticket>>((ref) {
  // Rebuild whenever the session changes so one account never sees another's data.
  ref.watch(authControllerProvider.select((state) => state.token));
  return ref.watch(eventsRepositoryProvider).myTickets();
});

final favoritesProvider = FutureProvider<List<Event>>((ref) {
  ref.watch(authControllerProvider.select((state) => state.token));
  return ref.watch(eventsRepositoryProvider).favorites();
});

final favoriteIdsProvider = Provider<Set<String>>(
  (ref) =>
      ref
          .watch(favoritesProvider)
          .value
          ?.map((event) => event.id)
          .toSet() ??
      const <String>{},
);

class DiscoverFilters {
  const DiscoverFilters({this.query = '', this.category});

  final String query;
  final String? category;

  DiscoverFilters copyWith({String? query, String? category, bool clearCategory = false}) {
    return DiscoverFilters(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
    );
  }
}

class DiscoverFiltersController extends Notifier<DiscoverFilters> {
  @override
  DiscoverFilters build() => const DiscoverFilters();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setCategory(String? category) => state = category == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(category: category);
}

final discoverFiltersProvider =
    NotifierProvider<DiscoverFiltersController, DiscoverFilters>(
  DiscoverFiltersController.new,
);

/// Events after applying the discover search + category filters.
final filteredEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  final events = ref.watch(eventsProvider);
  final filters = ref.watch(discoverFiltersProvider);

  return events.whenData((list) {
    final query = filters.query.trim().toLowerCase();
    return list.where((event) {
      final matchesCategory =
          filters.category == null || event.category == filters.category;
      final matchesQuery = query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.clubName.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  });
});

/// Toggles a favorite and refreshes the related providers.
Future<void> toggleFavorite(WidgetRef ref, String eventId) async {
  final favorite = ref.read(favoriteIdsProvider).contains(eventId);
  await ref
      .read(eventsRepositoryProvider)
      .setFavorite(eventId, favorite: !favorite);
  ref.invalidate(favoritesProvider);
}
