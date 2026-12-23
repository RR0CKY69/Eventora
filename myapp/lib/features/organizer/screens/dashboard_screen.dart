import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/stat_card.dart';
import '../../events/models/event.dart';
import '../providers/organizer_providers.dart';
import '../widgets/event_status.dart';

class OrganizerDashboardScreen extends ConsumerWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(organizerEventsProvider);
    final stats = ref.watch(organizerStatsProvider);
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final wide = MediaQuery.sizeOf(context).width >= 1100;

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
                  Text('Organizer Dashboard', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your events, registrations and attendance.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (!isMobile)
              PrimaryButton(
                label: 'Create Event',
                icon: Icons.add_rounded,
                onPressed: () => context.go('/organizer/events/new'),
              ),
          ],
        ),
        const SizedBox(height: 24),
        events.when(
          loading: () => const Column(
            children: [
              LoadingState(height: 100),
              SizedBox(height: 16),
              LoadingState(height: 220),
            ],
          ),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(organizerEventsProvider),
          ),
          data: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatsGrid(stats: stats),
              const SizedBox(height: 20),
              if (list.isEmpty)
                const _WelcomeCard()
              else if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _EventPerformance(events: list)),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _MyEventsPreview(events: list)),
                  ],
                )
              else ...[
                _EventPerformance(events: list),
                const SizedBox(height: 16),
                _MyEventsPreview(events: list),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.celebration_rounded,
                size: 32,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Welcome to Eventora!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Your event management workspace is ready. Create your first '
              'campus event to get started.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Create Your First Event',
              icon: Icons.add_rounded,
              onPressed: () => context.go('/organizer/events/new'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final OrganizerStats stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 360
                ? 2
                : 1;
        const spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        final cards = [
          StatCard(
            icon: Icons.event_rounded,
            value: '${stats.totalEvents}',
            label: 'My Events',
            color: AppColors.primary,
            soft: AppColors.lavender,
          ),
          StatCard(
            icon: Icons.groups_rounded,
            value: '${stats.totalRegistrations}',
            label: 'Total Registrations',
            color: AppColors.primary,
            soft: AppColors.lavender,
          ),
          StatCard(
            icon: Icons.check_circle_rounded,
            value: '${stats.checkedIn}',
            label: 'Checked In',
            color: const Color(0xFF0E9F6E),
            soft: AppColors.mintSoft,
          ),
          StatCard(
            icon: Icons.insights_rounded,
            value: '${(stats.attendanceRate * 100).toStringAsFixed(0)}%',
            label: 'Attendance Rate',
            color: const Color(0xFF0E9F6E),
            soft: AppColors.mintSoft,
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }
}

class _EventPerformance extends StatelessWidget {
  const _EventPerformance({required this.events});

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...events]..sort((a, b) => b.goingCount.compareTo(a.goingCount));
    final top = sorted.take(6).toList();
    final maxGoing = top.isEmpty
        ? 1
        : top.map((event) => event.goingCount).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Event Performance', style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              'Registrations per event.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            if (top.isEmpty)
              Text(
                'No events yet - create your first event.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final event in top) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      event.capacity == null
                          ? '${event.goingCount}'
                          : '${event.goingCount}/${event.capacity}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: maxGoing == 0 ? 0 : event.goingCount / maxGoing,
                    minHeight: 7,
                    backgroundColor: AppColors.lavender,
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _MyEventsPreview extends StatelessWidget {
  const _MyEventsPreview({required this.events});

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('My Events', style: theme.textTheme.titleMedium),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/organizer/events'),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (events.isEmpty)
              Text(
                'Nothing here yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final event in events.take(4))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.lavender,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.event_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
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
                            Text(
                              '${formatShortDate(event.startsAt)} · ${event.goingCount} registered',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      eventStatusBadge(event),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
