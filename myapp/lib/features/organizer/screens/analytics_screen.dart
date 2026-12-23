import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/stat_card.dart';
import '../providers/organizer_providers.dart';
import '../widgets/event_status.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(organizerEventsProvider);
    final stats = ref.watch(organizerStatsProvider);
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        isMobile ? 16 : 24,
        isMobile ? 16 : 28,
        40,
      ),
      children: [
        Text('Analytics', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'How your events are performing.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        events.when(
          loading: () => const Column(
            children: [
              LoadingState(height: 140),
              SizedBox(height: 16),
              LoadingState(height: 220),
            ],
          ),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(organizerEventsProvider),
          ),
          data: (list) => list.isEmpty
              ? const EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to analyze yet',
                  message:
                      'Create an event and analytics will appear here as students register.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AttendanceCard(stats: stats),
                          const SizedBox(width: 16),
                          Expanded(child: _TotalsGrid(stats: stats)),
                        ],
                      )
                    else ...[
                      _AttendanceCard(stats: stats),
                      const SizedBox(height: 12),
                      _TotalsGrid(stats: stats),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Attendance by event',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Checked-in attendees vs registrations.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            for (final event in list) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      event.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    event.goingCount == 0
                                        ? 'no registrations'
                                        : '${event.checkedInCount}/${event.goingCount} · ${((event.checkedInCount / event.goingCount) * 100).toStringAsFixed(0)}%',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  eventStatusBadge(event),
                                ],
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: event.goingCount == 0
                                      ? 0
                                      : event.checkedInCount / event.goingCount,
                                  minHeight: 7,
                                  backgroundColor: AppColors.lavender,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.stats});

  final OrganizerStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: stats.attendanceRate.clamp(0.0, 1.0),
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.lavender,
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(stats.attendanceRate * 100).toStringAsFixed(0)}%',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'attendance',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Overall attendance', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                SizedBox(
                  width: 150,
                  child: Text(
                    'Checked-in attendees across all of your events.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsGrid extends StatelessWidget {
  const _TotalsGrid({required this.stats});

  final OrganizerStats stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 480 ? 2 : 1;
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
            label: 'Registrations',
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
