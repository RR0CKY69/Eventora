import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/events/models/event.dart';
import '../../features/events/providers/events_providers.dart';
import 'event_card.dart';

class EventGrid extends ConsumerWidget {
  const EventGrid({
    super.key,
    required this.events,
    required this.favoriteIds,
    this.maxColumns = 3,
    this.spacing = 16,
  });

  final List<Event> events;
  final Set<String> favoriteIds;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registeredIds = ref
            .watch(ticketsProvider)
            .value
            ?.map((ticket) => ticket.eventId)
            .toSet() ??
        const <String>{};

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 980
            ? maxColumns
            : constraints.maxWidth >= 560
                ? math.min(2, maxColumns)
                : 1;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final event in events)
              SizedBox(
                width: itemWidth,
                child: EventCard(
                  event: event,
                  isFavorite: favoriteIds.contains(event.id),
                  isRegistered: registeredIds.contains(event.id),
                  onFavoriteToggle: () => toggleFavorite(ref, event.id),
                  onTap: () => context.push('/events/${event.id}'),
                ),
              ),
          ],
        );
      },
    );
  }
}
