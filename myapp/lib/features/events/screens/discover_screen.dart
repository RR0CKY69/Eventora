import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/event_cover.dart';
import '../../../core/widgets/event_grid.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/providers/auth_providers.dart';
import '../../clubs/providers/clubs_providers.dart';
import '../models/event.dart';
import '../models/ticket.dart';
import '../providers/events_providers.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 720;
    final showRail = width >= 1280;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        isMobile ? 16 : 24,
        isMobile ? 16 : 28,
        40,
      ),
      children: [
        _PageHeader(isMobile: isMobile),
        const SizedBox(height: 20),
        if (isMobile) ...[
          SearchField(
            onChanged: (value) =>
                ref.read(discoverFiltersProvider.notifier).setQuery(value),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _MainColumn(isMobile: isMobile)),
            if (showRail) ...[
              const SizedBox(width: 24),
              const SizedBox(width: 330, child: _RightRail()),
            ],
          ],
        ),
      ],
    );
  }
}

class _PageHeader extends ConsumerWidget {
  const _PageHeader({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;

    if (isMobile) {
      final hour = DateTime.now().hour;
      final greeting = hour < 12
          ? 'Good morning'
          : hour < 18
              ? 'Good afternoon'
              : 'Good evening';
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting,',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  user?.name.split(' ').first ?? 'there',
                  style: theme.textTheme.headlineMedium,
                ),
              ],
            ),
          ),
          if (user != null) AppAvatar(name: user.name),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Discover campus life', style: theme.textTheme.headlineLarge),
            const SizedBox(width: 8),
            const Icon(
              Icons.auto_awesome_rounded,
              size: 22,
              color: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Find events, meet people, get involved.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MainColumn extends ConsumerWidget {
  const _MainColumn({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filters = ref.watch(discoverFiltersProvider);
    final events = ref.watch(filteredEventsProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Hero(isMobile: isMobile),
        const SizedBox(height: 24),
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
        const SizedBox(height: 28),
        SectionHeader(
          title: 'Featured this week',
          actionLabel: 'View all',
          onAction: () => context.go('/events'),
        ),
        const SizedBox(height: 16),
        events.when(
          loading: () => const EventGridSkeleton(),
          error: (error, _) => ErrorState(
            message: error.toString(),
            onRetry: () => ref.invalidate(eventsProvider),
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No events match',
                  message: 'Try a different search or category.',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    ref.read(discoverFiltersProvider.notifier)
                      ..setQuery('')
                      ..setCategory(null);
                  },
                )
              : EventGrid(
                  events: list.take(6).toList(),
                  favoriteIds: favoriteIds,
                ),
        ),
        const SizedBox(height: 32),
        SectionHeader(
          title: 'Happening soon',
          actionLabel: 'Full schedule',
          onAction: () => context.go('/events'),
        ),
        const SizedBox(height: 12),
        if (events.value != null)
          for (final event in events.value!.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _UpcomingRow(event: event),
            )
        else
          const LoadingState(height: 72),
        if (events.value != null && events.value!.isEmpty)
          Text(
            'Nothing scheduled yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.primary],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -90,
            child: _Glow(
              color: AppColors.secondary.withValues(alpha: 0.55),
              size: 280,
            ),
          ),
          Positioned(
            right: 90,
            bottom: -110,
            child: _Glow(
              color: AppColors.mint.withValues(alpha: 0.18),
              size: 240,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isMobile ? 22 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Text(
                    'CAMPUS EVENTS PLATFORM',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 9.5,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    'Make your next campus moment count',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: isMobile ? 26 : 34,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Find events, meet people, get involved.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => context.go('/events'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Explore events'),
                          if (!isMobile) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, size: 16),
                          ],
                        ],
                      ),
                    ),
                    if (!isMobile)
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => context.go('/tickets'),
                        child: const Text('My tickets'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push('/events/${event.id}'),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: EventCover(event: event, height: 56),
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
                      event.clubName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatShortDate(event.startsAt)} · ${formatTime(event.startsAt)} · ${event.location}',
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
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CategoryBadge(category: event.category),
                  const SizedBox(height: 6),
                  Text(
                    '${event.goingCount} going',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RightRail extends ConsumerWidget {
  const _RightRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsProvider).value ?? const <Ticket>[];
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final followed = ref.watch(followedClubsProvider).value ?? const [];
    final isOrganizer =
        ref.watch(authControllerProvider).user?.isOrganizer ?? false;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your campus at a glance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'A quick summary of your event activity.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.event_available_rounded,
                        value: '${tickets.length}',
                        label: 'Events joined',
                        color: AppColors.primary,
                        soft: AppColors.lavender,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        icon: Icons.confirmation_number_rounded,
                        value:
                            '${tickets.where((t) => !t.isCheckedIn).length}',
                        label: 'Active ticket',
                        color: const Color(0xFF0E9F6E),
                        soft: AppColors.mintSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.groups_rounded,
                        value: '${followed.length}',
                        label: 'Clubs following',
                        color: const Color(0xFF0E9F6E),
                        soft: AppColors.mintSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        icon: Icons.bookmark_rounded,
                        value: '${favorites.length}',
                        label: 'Saved events',
                        color: AppColors.primary,
                        soft: AppColors.lavender,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _NextTicketCard(ticket: tickets.isEmpty ? null : tickets.first),
        const SizedBox(height: 16),
        _Callout(isOrganizer: isOrganizer),
      ],
    );
  }
}

class _NextTicketCard extends StatelessWidget {
  const _NextTicketCard({required this.ticket});

  final Ticket? ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = ticket;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Your next ticket', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (current != null)
                  StatusBadge(
                    label: current.isCheckedIn ? 'Checked in' : 'Confirmed',
                    tone: current.isCheckedIn ? BadgeTone.mint : BadgeTone.purple,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (current == null)
              Column(
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    size: 32,
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No tickets yet',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'RSVP to an event to get your first ticket.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/events'),
                    child: const Text('Browse events'),
                  ),
                ],
              )
            else ...[
              Text(
                current.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                current.clubName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  QrImageView(
                    data: current.qrToken,
                    size: 66,
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MiniMeta(
                          icon: Icons.calendar_today_rounded,
                          text: formatShortDate(current.startsAt),
                        ),
                        const SizedBox(height: 4),
                        _MiniMeta(
                          icon: Icons.place_outlined,
                          text: current.location,
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                          ),
                          onPressed: () => context.go('/tickets'),
                          child: const Text('Open ticket'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  const _MiniMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                ),
          ),
        ),
      ],
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.isOrganizer});

  final bool isOrganizer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOrganizer ? 'Want to create an event?' : 'Find your people',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  isOrganizer
                      ? 'Organize, manage and grow your club activities on Eventora.'
                      : 'Follow clubs and never miss what they host.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.go(
                isOrganizer ? '/organizer/events/new' : '/clubs',
              ),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
