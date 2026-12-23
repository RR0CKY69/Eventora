import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../events/providers/events_providers.dart';
import '../widgets/ticket_card.dart';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tickets = ref.watch(ticketsProvider);
    final isMobile = MediaQuery.sizeOf(context).width < 720;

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
        const SizedBox(height: 24),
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
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.confirmation_number_outlined,
                  title: 'No tickets yet',
                  message: 'RSVP to an event and your ticket will appear here.',
                  actionLabel: 'Browse events',
                  onAction: () => context.go('/events'),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      children: [
                        for (final ticket in list)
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
