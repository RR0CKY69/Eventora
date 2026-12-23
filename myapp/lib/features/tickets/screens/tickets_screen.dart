import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../events/models/ticket.dart';
import '../../events/providers/events_providers.dart';
import '../widgets/ticket_card.dart';

enum _TicketFilter { upcoming, past, all }

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  _TicketFilter _filter = _TicketFilter.upcoming;

  List<Ticket> _apply(List<Ticket> tickets) {
    final now = DateTime.now();
    return switch (_filter) {
      _TicketFilter.upcoming =>
        tickets.where((t) => !t.startsAt.isBefore(now)).toList(),
      _TicketFilter.past =>
        tickets.where((t) => t.startsAt.isBefore(now)).toList(),
      _TicketFilter.all => tickets,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tickets = ref.watch(ticketsProvider);
    final isMobile = MediaQuery.sizeOf(context).width < 720;

    List<Ticket> all = const [];
    tickets.whenData((list) => all = list);
    final filtered = _apply(all);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        isMobile ? 16 : 24,
        isMobile ? 16 : 28,
        40,
      ),
      children: [
        Text('My Tickets', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Your digital passes, ready for check-in.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _FilterPill(
              label: 'Upcoming',
              selected: _filter == _TicketFilter.upcoming,
              onTap: () => setState(() => _filter = _TicketFilter.upcoming),
            ),
            const SizedBox(width: 8),
            _FilterPill(
              label: 'Past',
              selected: _filter == _TicketFilter.past,
              onTap: () => setState(() => _filter = _TicketFilter.past),
            ),
            const SizedBox(width: 8),
            _FilterPill(
              label: 'All',
              selected: _filter == _TicketFilter.all,
              onTap: () => setState(() => _filter = _TicketFilter.all),
            ),
          ],
        ),
        const SizedBox(height: 20),
        tickets.when(
          loading: () => const Column(
            children: [
              LoadingState(height: 220),
              SizedBox(height: 16),
              LoadingState(height: 220),
            ],
          ),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(ticketsProvider),
          ),
          data: (_) => filtered.isEmpty
              ? EmptyState(
                  icon: Icons.confirmation_number_outlined,
                  title: _filter == _TicketFilter.past
                      ? 'No past tickets'
                      : 'No tickets yet',
                  message: _filter == _TicketFilter.past
                      ? 'Tickets for events you attended will appear here.'
                      : 'RSVP to an event and your ticket will appear here.',
                  actionLabel: 'Browse events',
                  onAction: () => context.go('/events'),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      children: [
                        for (final ticket in filtered)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: TicketCard(ticket: ticket),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
