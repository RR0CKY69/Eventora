import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/event_grid.dart';
import '../../../core/widgets/loading_state.dart';
import '../../events/providers/events_providers.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorites = ref.watch(favoritesProvider);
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
        Text('Saved Events', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Events you bookmarked to decide later.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        favorites.when(
          loading: () => const EventGridSkeleton(),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(favoritesProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Nothing saved yet',
                  message: 'Tap the heart on an event to save it here.',
                  actionLabel: 'Browse events',
                  onAction: () => context.go('/events'),
                )
              : EventGrid(events: list, favoriteIds: favoriteIds, maxColumns: 4),
        ),
      ],
    );
  }
}
