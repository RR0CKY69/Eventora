import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_state.dart';
import '../models/event.dart';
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

      if (!mounted) return;
      final waitlisted = result['status'] == 'waitlist';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            waitlisted
                ? 'Event is full - you are on the waitlist.'
                : 'You are going! Your ticket is under "Tickets".',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(eventDetailsProvider(widget.eventId));

    return Scaffold(
      appBar: AppBar(title: const Text('Event')),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(eventDetailsProvider(widget.eventId)),
        ),
        data: (event) => _EventDetails(
          event: event,
          busy: _busy,
          onRsvp: _rsvp,
        ),
      ),
    );
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({
    required this.event,
    required this.busy,
    required this.onRsvp,
  });

  final Event event;
  final bool busy;
  final VoidCallback onRsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(event.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          event.clubName,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 20),
        _InfoRow(
          icon: Icons.calendar_today_outlined,
          text: formatEventDate(event.startsAt),
        ),
        _InfoRow(icon: Icons.place_outlined, text: event.location),
        _InfoRow(
          icon: Icons.group_outlined,
          text: event.capacity == null
              ? '${event.goingCount} going'
              : '${event.goingCount} / ${event.capacity} going',
        ),
        const SizedBox(height: 20),
        Text('About', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          event.description.isEmpty ? 'No description.' : event.description,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: busy ? null : onRsvp,
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(event.isFull
                  ? Icons.hourglass_empty
                  : Icons.confirmation_number_outlined),
          label: Text(event.isFull ? 'Join waitlist' : 'Get ticket'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
