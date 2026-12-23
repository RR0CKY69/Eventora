import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../events/models/event.dart';
import '../../events/providers/events_providers.dart';
import '../providers/organizer_providers.dart';
import '../widgets/event_status.dart';

class MyEventsScreen extends ConsumerWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(organizerEventsProvider);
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
                  Text('My Events', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Everything your club is organizing.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            PrimaryButton(
              label: isMobile ? 'New' : 'Create Event',
              icon: Icons.add_rounded,
              onPressed: () => context.go('/organizer/events/new'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        events.when(
          loading: () => const Column(
            children: [
              LoadingState(height: 90),
              SizedBox(height: 12),
              LoadingState(height: 90),
            ],
          ),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(organizerEventsProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.event_note_rounded,
                  title: 'No events yet',
                  message: 'Create your first event and it will show up here.',
                  actionLabel: 'Create event',
                  onAction: () => context.go('/organizer/events/new'),
                )
              : Column(
                  children: [
                    for (final event in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MyEventRow(event: event),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _MyEventRow extends ConsumerWidget {
  const _MyEventRow({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 720;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.event_rounded,
                size: 22,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatShortDate(event.startsAt)} · ${formatTime(event.startsAt)} · ${event.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.goingCount} registered · ${event.checkedInCount} checked in',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 8),
              eventStatusBadge(event),
            ],
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              tooltip: 'Event actions',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (value) async {
                switch (value) {
                  case 'edit':
                    context.go('/organizer/events/${event.id}/edit');
                  case 'attendees':
                    context.go('/organizer/events/${event.id}/attendees');
                  case 'delete':
                    await _confirmDelete(context, ref);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Edit event'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'attendees',
                  child: Row(
                    children: [
                      Icon(Icons.people_outline_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Attendees'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: AppColors.danger),
                      SizedBox(width: 10),
                      Text('Delete', style: TextStyle(color: AppColors.danger)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text(
          '"${event.title}" and all of its registrations will be permanently '
          'removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(organizerRepositoryProvider).delete(event.id);
      ref.invalidate(organizerEventsProvider);
      ref.invalidate(eventsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event deleted.')),
      );
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
}
