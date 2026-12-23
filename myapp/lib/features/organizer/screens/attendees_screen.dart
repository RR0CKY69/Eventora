import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../events/models/event.dart';
import '../models/attendee.dart';
import '../providers/organizer_providers.dart';

class AttendeesScreen extends ConsumerWidget {
  const AttendeesScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final attendees = ref.watch(attendeesProvider(eventId));
    final events = ref.watch(organizerEventsProvider).value ?? const <Event>[];

    Event? event;
    for (final candidate in events) {
      if (candidate.id == eventId) {
        event = candidate;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => context.go('/organizer/events'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('My events'),
                ),
                const SizedBox(height: 4),
                Text(
                  event?.title ?? 'Attendees',
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Registrations for this event.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                attendees.when(
                  loading: () => const Column(
                    children: [
                      LoadingState(height: 80),
                      SizedBox(height: 10),
                      LoadingState(height: 80),
                    ],
                  ),
                  error: (error, _) => ErrorState(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(attendeesProvider(eventId)),
                  ),
                  data: (list) {
                    final going = list.where((a) => a.isGoing).length;
                    final checkedIn = list.where((a) => a.isCheckedIn).length;
                    final waitlist = list
                        .where((a) => a.status == 'waitlist')
                        .length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _SummaryChip(
                              label: 'Total',
                              value: '${list.length}',
                              color: AppColors.primary,
                              soft: AppColors.lavender,
                            ),
                            _SummaryChip(
                              label: 'Going',
                              value: '$going',
                              color: const Color(0xFF0E9F6E),
                              soft: AppColors.mintSoft,
                            ),
                            _SummaryChip(
                              label: 'Checked in',
                              value: '$checkedIn',
                              color: AppColors.primary,
                              soft: AppColors.lavender,
                            ),
                            if (waitlist > 0)
                              _SummaryChip(
                                label: 'Waitlist',
                                value: '$waitlist',
                                color: const Color(0xFFB7791F),
                                soft: const Color(0xFFFFF4E0),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (list.isEmpty)
                          const EmptyState(
                            icon: Icons.people_outline_rounded,
                            title: 'No registrations yet',
                            message:
                                'Attendees appear here as students RSVP.',
                          )
                        else
                          for (final attendee in list)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _AttendeeRow(attendee: attendee),
                            ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.soft,
  });

  final String label;
  final String value;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 13,
              ),
            ),
            TextSpan(
              text: label,
              style: TextStyle(
                color: color.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendeeRow extends StatelessWidget {
  const _AttendeeRow({required this.attendee});

  final Attendee attendee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, tone) = attendee.isCheckedIn
        ? ('Checked in', BadgeTone.purple)
        : attendee.status == 'waitlist'
            ? ('Waitlist', BadgeTone.amber)
            : attendee.status == 'cancelled'
                ? ('Cancelled', BadgeTone.grey)
                : ('Going', BadgeTone.mint);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.lavender,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                attendee.initials,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(attendee.name, style: theme.textTheme.titleSmall),
                  Text(
                    attendee.email,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(label: label, tone: tone),
            const SizedBox(width: 8),
            Icon(
              attendee.isCheckedIn
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: attendee.isCheckedIn
                  ? const Color(0xFF0E9F6E)
                  : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
