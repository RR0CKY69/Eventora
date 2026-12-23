import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_style.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/event_grid.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/search_field.dart';
import '../models/event.dart';
import '../providers/events_providers.dart';

enum _EventSort { date, popular }

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  _EventSort _sort = _EventSort.date;

  List<Event> _sorted(List<Event> events) {
    final list = [...events];
    switch (_sort) {
      case _EventSort.date:
        list.sort((a, b) => a.startsAt.compareTo(b.startsAt));
      case _EventSort.popular:
        list.sort((a, b) => b.goingCount.compareTo(a.goingCount));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = ref.watch(filteredEventsProvider);
    final filters = ref.watch(discoverFiltersProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final isMobile = MediaQuery.sizeOf(context).width < 720;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        isMobile ? 16 : 24,
        isMobile ? 16 : 28,
        40,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('All events', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(
                    'The full campus calendar, in one place.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<_EventSort>(
              tooltip: 'Sort events',
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _EventSort.date,
                  child: Text('Sort by date'),
                ),
                PopupMenuItem(
                  value: _EventSort.popular,
                  child: Text('Most popular'),
                ),
              ],
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.swap_vert_rounded, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _sort == _EventSort.date ? 'Date' : 'Popular',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (isMobile) ...[
          SearchField(
            onChanged: (value) =>
                ref.read(discoverFiltersProvider.notifier).setQuery(value),
          ),
          const SizedBox(height: 16),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              CategoryChip(
                category: 'all',
                selected: filters.category == null,
                onTap: () =>
                    ref.read(discoverFiltersProvider.notifier).setCategory(null),
              ),
              for (final category in CategoryStyle.all)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: CategoryChip(
                    category: category,
                    selected: filters.category == category,
                    onTap: () => ref
                        .read(discoverFiltersProvider.notifier)
                        .setCategory(category),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        events.when(
          loading: () => const EventGridSkeleton(),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(eventsProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No events found',
                message: 'Try a different search or category filter.',
                actionLabel: 'Clear filters',
                onAction: () {
                  ref.read(discoverFiltersProvider.notifier)
                    ..setQuery('')
                    ..setCategory(null);
                },
              );
            }
            final sorted = _sorted(list);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${sorted.length} ${sorted.length == 1 ? 'event' : 'events'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                EventGrid(events: sorted, favoriteIds: favoriteIds),
              ],
            );
          },
        ),
      ],
    );
  }
}
