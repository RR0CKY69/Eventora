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
import '../providers/events_providers.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        Text('All events', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'The full campus calendar, in one place.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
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
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.event_busy_rounded,
                  title: 'No events found',
                  message: 'Try a different search or category filter.',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    ref.read(discoverFiltersProvider.notifier)
                      ..setQuery('')
                      ..setCategory(null);
                  },
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${list.length} ${list.length == 1 ? 'event' : 'events'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    EventGrid(events: list, favoriteIds: favoriteIds),
                  ],
                ),
        ),
      ],
    );
  }
}
