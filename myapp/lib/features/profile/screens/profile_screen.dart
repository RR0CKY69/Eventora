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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();

    final tickets = ref.watch(ticketsProvider).value ?? const [];
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final followed = ref.watch(followedClubsProvider).value ?? const [];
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
                      Chip(
                        label: Text(user.isOrganizer ? 'Organizer' : 'Student'),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.lavender,
                        side: BorderSide.none,
                        labelStyle: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
                    icon: Icons.favorite_rounded,
                    value: '${favorites.length}',
                    label: 'Saved',
                    color: const Color(0xFF0E9F6E),
                    soft: AppColors.mintSoft,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.groups_rounded,
                    value: '${followed.length}',
                    label: 'Clubs',
                    color: AppColors.primary,
                    soft: AppColors.lavender,
                  ),
                ),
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
            onTap: () => _showAccountDialog(context, user),
          ),
          const Divider(),
          _SettingsTile(
            icon: Icons.confirmation_number_outlined,
            title: 'My RSVPs & tickets',
            trailing: '${tickets.length}',
            onTap: () => context.go('/tickets'),
          ),
          const Divider(),
          _SettingsTile(
            icon: Icons.favorite_border_rounded,
            title: 'Favorite events',
            trailing: '${favorites.length}',
            onTap: () => context.go('/saved'),
          ),
          const Divider(),
          _SettingsTile(
            icon: Icons.groups_outlined,
            title: 'Followed clubs',
            trailing: '${followed.length}',
            onTap: () => context.go('/clubs'),
          ),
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

  void _showAccountDialog(BuildContext context, User user) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Account settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogRow(label: 'Name', value: user.name),
            _DialogRow(label: 'Email', value: user.email),
            _DialogRow(label: 'Role', value: user.role),
            const SizedBox(height: 12),
            Text(
              'Editing your account details is planned for a later sprint.',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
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

class _DialogRow extends StatelessWidget {
  const _DialogRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
