import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/models/user.dart';
import '../../auth/providers/auth_providers.dart';
import '../../clubs/providers/clubs_providers.dart';
import '../../events/providers/events_providers.dart';
import '../../organizer/providers/organizer_providers.dart';
import '../widgets/account_dialogs.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _editHandled = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();

    if (!_editHandled &&
        GoRouterState.of(context).uri.queryParameters['edit'] == 'true') {
      _editHandled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showEditProfileDialog(context);
      });
    }

    return user.isOrganizer
        ? _OrganizerProfile(user: user)
        : _StudentProfile(user: user);
  }
}

class _StudentProfile extends ConsumerWidget {
  const _StudentProfile({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsProvider).value ?? const [];
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final followed = ref.watch(followedClubsProvider).value ?? const [];

    return _ProfileLayout(
      user: user,
      stats: [
        _StatData(
          icon: Icons.event_available_rounded,
          value: '${tickets.length}',
          label: 'Events joined',
          color: AppColors.primary,
          soft: AppColors.lavender,
        ),
        _StatData(
          icon: Icons.favorite_rounded,
          value: '${favorites.length}',
          label: 'Saved',
          color: const Color(0xFF0E9F6E),
          soft: AppColors.mintSoft,
        ),
        _StatData(
          icon: Icons.groups_rounded,
          value: '${followed.length}',
          label: 'Clubs',
          color: AppColors.primary,
          soft: AppColors.lavender,
        ),
      ],
      tiles: [
        _TileData(
          icon: Icons.confirmation_number_outlined,
          title: 'My RSVPs & tickets',
          trailing: '${tickets.length}',
          onTap: () => context.go('/tickets'),
        ),
        _TileData(
          icon: Icons.favorite_border_rounded,
          title: 'Favorite events',
          trailing: '${favorites.length}',
          onTap: () => context.go('/saved'),
        ),
        _TileData(
          icon: Icons.groups_outlined,
          title: 'Followed clubs',
          trailing: '${followed.length}',
          onTap: () => context.go('/clubs'),
        ),
      ],
    );
  }
}

class _OrganizerProfile extends ConsumerWidget {
  const _OrganizerProfile({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(organizerStatsProvider);

    return _ProfileLayout(
      user: user,
      stats: [
        _StatData(
          icon: Icons.event_rounded,
          value: '${stats.totalEvents}',
          label: 'My events',
          color: AppColors.primary,
          soft: AppColors.lavender,
        ),
        _StatData(
          icon: Icons.groups_rounded,
          value: '${stats.totalRegistrations}',
          label: 'Registrations',
          color: AppColors.primary,
          soft: AppColors.lavender,
        ),
        _StatData(
          icon: Icons.check_circle_rounded,
          value: '${stats.checkedIn}',
          label: 'Checked in',
          color: const Color(0xFF0E9F6E),
          soft: AppColors.mintSoft,
        ),
      ],
      tiles: [
        _TileData(
          icon: Icons.dashboard_outlined,
          title: 'Organizer dashboard',
          onTap: () => context.go('/organizer/dashboard'),
        ),
        _TileData(
          icon: Icons.event_outlined,
          title: 'My events',
          onTap: () => context.go('/organizer/events'),
        ),
      ],
    );
  }
}

class _StatData {
  const _StatData({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color soft;
}

class _TileData {
  const _TileData({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
}

class _ProfileLayout extends ConsumerWidget {
  const _ProfileLayout({
    required this.user,
    required this.stats,
    required this.tiles,
  });

  final User user;
  final List<_StatData> stats;
  final List<_TileData> tiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final wide = MediaQuery.sizeOf(context).width >= 1100;

    final infoCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                AppAvatar(name: user.name, size: 68),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              user.isOrganizer ? 'Organizer' : 'Student',
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppColors.lavender,
                            side: BorderSide.none,
                            labelStyle: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 30),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                            onPressed: () => showEditProfileDialog(context),
                            icon: const Icon(Icons.edit_outlined, size: 14),
                            label: const Text('Edit profile'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      icon: stats[i].icon,
                      value: stats[i].value,
                      label: stats[i].label,
                      color: stats[i].color,
                      soft: stats[i].soft,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    final settingsCard = Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.manage_accounts_outlined,
            title: 'Account settings',
            subtitle: 'Name, email and role',
            onTap: () => showAccountInfoDialog(context, user),
          ),
          for (final tile in tiles) ...[
            const Divider(),
            _SettingsTile(
              icon: tile.icon,
              title: tile.title,
              trailing: tile.trailing,
              onTap: tile.onTap,
            ),
          ],
          const Divider(),
          _SettingsTile(
            icon: Icons.logout_rounded,
            title: 'Log out',
            destructive: true,
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        isMobile ? 16 : 24,
        isMobile ? 16 : 28,
        40,
      ),
      children: [
        Text('Profile', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Your account and campus activity.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: infoCard),
              const SizedBox(width: 24),
              Expanded(flex: 2, child: settingsCard),
            ],
          )
        else ...[
          infoCard,
          const SizedBox(height: 16),
          settingsCard,
        ],
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.danger : AppColors.textPrimary;
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        size: 20,
        color: destructive ? AppColors.danger : AppColors.primary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
