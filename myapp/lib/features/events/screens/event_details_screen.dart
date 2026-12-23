import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/event_cover.dart';
import '../../../core/widgets/event_grid.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/utils/formatters.dart';
import '../models/event.dart';
import '../models/ticket.dart';
import '../providers/events_providers.dart';

class EventDetailsScreen extends ConsumerStatefulWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends ConsumerState<EventDetailsScreen> {
  bool _busy = false;

  Future<void> _rsvp() async {
    setState(() => _busy = true);
    try {
      final result =
          await ref.read(eventsRepositoryProvider).rsvp(widget.eventId);
      ref.invalidate(eventDetailsProvider(widget.eventId));
      ref.invalidate(ticketsProvider);
      ref.invalidate(eventsProvider);

      if (!mounted) return;
      final waitlisted = result['status'] == 'waitlist';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            waitlisted
                ? 'Event is full - you are on the waitlist.'
                : 'You are going! Your ticket is under Tickets.',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    setState(() => _busy = true);
    try {
      await ref.read(eventsRepositoryProvider).cancelRsvp(widget.eventId);
      ref.invalidate(eventDetailsProvider(widget.eventId));
      ref.invalidate(ticketsProvider);
      ref.invalidate(eventsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('RSVP cancelled.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(eventDetailsProvider(widget.eventId));
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final tickets = ref.watch(ticketsProvider).value ?? const <Ticket>[];
    final allEvents = ref.watch(eventsProvider).value ?? const <Event>[];

    Ticket? myTicket;
    for (final ticket in tickets) {
      if (ticket.eventId == widget.eventId) {
        myTicket = ticket;
        break;
      }
    }

    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return details.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: ErrorState(
          message: error.toString(),
          onRetry: () => ref.invalidate(eventDetailsProvider(widget.eventId)),
        ),
      ),
      data: (event) {
        final related = allEvents
            .where(
              (e) =>
                  e.id != event.id &&
                  (e.category == event.category || e.clubName == event.clubName),
            )
            .take(3)
            .toList();

        final info = _MainInfo(event: event);
        final side = _SideCard(
          event: event,
          ticket: myTicket,
          busy: _busy,
          isFavorite: favoriteIds.contains(event.id),
          onRsvp: _rsvp,
          onCancel: _cancel,
          onFavorite: () => toggleFavorite(ref, event.id),
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 28,
            isMobile ? 8 : 16,
            isMobile ? 16 : 28,
            40,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/events');
                  }
                },
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to events'),
              ),
            ),
            const SizedBox(height: 8),
            EventCover(
              event: event,
              height: wide ? 260 : 170,
              borderRadius: BorderRadius.circular(20),
            ),
            const SizedBox(height: 20),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 24),
                  SizedBox(width: 340, child: side),
                ],
              )
            else ...[
              info,
              const SizedBox(height: 16),
              side,
            ],
            if (related.isNotEmpty) ...[
              const SizedBox(height: 32),
              const SectionHeader(title: 'You might also like'),
              const SizedBox(height: 12),
              EventGrid(
                events: related,
                favoriteIds: favoriteIds,
                maxColumns: 3,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MainInfo extends StatelessWidget {
  const _MainInfo({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.clubName, style: theme.textTheme.titleSmall),
                Text(
                  'Organizer',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _MetaChip(
              icon: Icons.calendar_today_rounded,
              text: formatEventDate(event.startsAt),
            ),
            _MetaChip(icon: Icons.place_outlined, text: event.location),
            _MetaChip(
              icon: Icons.people_outline_rounded,
              text: '${event.goingCount} going',
            ),
            if (event.capacity != null)
              _MetaChip(
                icon: Icons.confirmation_number_outlined,
                text: '${event.capacity} spots',
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('About this event', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          event.description.isEmpty ? 'No description provided.' : event.description,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.event,
    required this.ticket,
    required this.busy,
    required this.isFavorite,
    required this.onRsvp,
    required this.onCancel,
    required this.onFavorite,
  });

  final Event event;
  final Ticket? ticket;
  final bool busy;
  final bool isFavorite;
  final VoidCallback onRsvp;
  final VoidCallback onCancel;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final going = event.goingCount;
    final capacity = event.capacity;
    final progress = capacity == null || capacity == 0
        ? null
        : (going / capacity).clamp(0.0, 1.0);
    final spotsLeft = capacity == null ? null : (capacity - going).clamp(0, capacity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        monthShort(event.startsAt).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        dayNumber(event.startsAt),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        relativeDay(event.startsAt),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Starts at ${formatTime(event.startsAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (capacity != null) ...[
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.lavender,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '$going registered',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    event.isFull ? 'Event full' : '$spotsLeft spots left',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: event.isFull
                          ? AppColors.danger
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            if (ticket != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: Color(0xFF0E9F6E),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ticket!.isWaitlist
                            ? 'You are on the waitlist'
                            : 'You are going!',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF0E9F6E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: busy ? null : onCancel,
                child: const Text('Cancel RSVP'),
              ),
            ] else
              PrimaryButton(
                label: event.isFull ? 'Join waitlist' : 'RSVP Now',
                icon: Icons.confirmation_number_outlined,
                expand: true,
                loading: busy,
                onPressed: onRsvp,
              ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: isFavorite ? 'Saved to favorites' : 'Save event',
              icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              expand: true,
              onPressed: onFavorite,
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () => _share(context),
              icon: const Icon(Icons.share_outlined, size: 16),
              label: const Text('Share event'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context) async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Check out "${event.title}" by ${event.clubName} on Eventora!\n'
            '${formatEventDate(event.startsAt)} · ${event.location}',
      ),
    );
  }
}
