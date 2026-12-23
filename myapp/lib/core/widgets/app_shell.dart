import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'app_avatar.dart';
import 'primary_button.dart';
import 'search_field.dart';
import '../../features/auth/models/user.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/events/providers/events_providers.dart';
import '../../features/profile/widgets/account_dialogs.dart';

class ShellNavItem {
  const ShellNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
    this.exact = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  final bool exact;
}

bool _isActive(BuildContext context, ShellNavItem item) {
  final path = GoRouterState.of(context).uri.path;
  if (item.exact) return path == item.route;
  return path == item.route || path.startsWith('${item.route}/');
}

/// Dark navigation sidebar used on wide screens.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.items,
    this.secondaryLabel,
    this.secondaryItems = const [],
    this.footer,
    this.showTagline = true,
  });

  final List<ShellNavItem> items;
  final String? secondaryLabel;
  final List<ShellNavItem> secondaryItems;
  final Widget? footer;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 264,
      color: AppColors.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Eventora',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Campus Events Platform',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final item in items) _SidebarTile(item: item),
          if (secondaryItems.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Text(
                (secondaryLabel ?? 'More').toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final item in secondaryItems) _SidebarTile(item: item),
          ],
          const Spacer(),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: footer!,
            ),
          if (showTagline)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discover Events.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    'Connect People.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    'Create Experiences.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 44,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({required this.item});

  final ShellNavItem item;

  @override
  Widget build(BuildContext context) {
    final active = _isActive(context, item);
    final color = active ? Colors.white : Colors.white.withValues(alpha: 0.65);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Material(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(item.route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(active ? item.activeIcon : item.icon, size: 20, color: color),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Top bar for wide layouts: search (or a title), notifications and account.
class AppTopBar extends ConsumerWidget {
  const AppTopBar({super.key, this.showSearch = true, this.title});

  final bool showSearch;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (title != null)
            Text(title!, style: theme.textTheme.titleLarge)
          else if (showSearch)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SearchField(
                onChanged: (value) =>
                    ref.read(discoverFiltersProvider.notifier).setQuery(value),
              ),
            ),
          const Spacer(),
          const _NotificationBell(),
          const SizedBox(width: 12),
          if (user != null) ProfileMenu(user: user),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          size: 40,
          background: AppColors.surface,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No new notifications')),
          ),
        ),
        Positioned(
          right: 11,
          top: 11,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narrow = MediaQuery.sizeOf(context).width < 720;
    if (narrow) {
      return InkWell(
        onTap: () => showProfileMenuSheet(context, ref, user),
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AppAvatar(name: user.name, size: 40),
        ),
      );
    }

    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 54),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) async {
        switch (value) {
          case 'profile':
            context.go('/profile');
          case 'edit':
            await showEditProfileDialog(context);
          case 'settings':
            showAccountInfoDialog(context, user);
          case 'organizer':
            context.go('/organizer/dashboard');
          case 'logout':
            await ref.read(authControllerProvider.notifier).logout();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: theme.textTheme.titleSmall),
              Text(
                user.email,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 18),
              SizedBox(width: 10),
              Text('View profile'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 10),
              Text('Edit profile'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.manage_accounts_outlined, size: 18),
              SizedBox(width: 10),
              Text('Account settings'),
            ],
          ),
        ),
        if (user.isOrganizer)
          const PopupMenuItem<String>(
            value: 'organizer',
            child: Row(
              children: [
                Icon(Icons.dashboard_outlined, size: 18),
                SizedBox(width: 10),
                Text('Organizer dashboard'),
              ],
            ),
          ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18),
              SizedBox(width: 10),
              Text('Sign out'),
            ],
          ),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(name: user.name),
          const SizedBox(width: 10),
          SizedBox(
            width: 128,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  user.isOrganizer ? 'Organizer' : 'Student',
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
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// Mobile account menu (bottom sheet) - the narrow-screen counterpart of the
/// avatar dropdown.
Future<void> showProfileMenuSheet(
  BuildContext context,
  WidgetRef ref,
  User user,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: AppAvatar(name: user.name, size: 44),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(user.email),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('View profile'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.go('/profile');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit profile'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                showEditProfileDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('Account settings'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                showAccountInfoDialog(context, user);
              },
            ),
            if (user.isOrganizer)
              ListTile(
                leading: const Icon(Icons.dashboard_outlined),
                title: const Text('Organizer dashboard'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.go('/organizer/dashboard');
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
              title: const Text(
                'Sign out',
                style: TextStyle(color: AppColors.danger),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                ref.read(authControllerProvider.notifier).logout();
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Bottom navigation used on phones, with an optional raised Create action.
class AppMobileNav extends StatelessWidget {
  const AppMobileNav({super.key, required this.items, this.createRoute});

  final List<ShellNavItem> items;
  final String? createRoute;

  @override
  Widget build(BuildContext context) {
    final half = items.length ~/ 2;
    final left = items.take(half).toList();
    final right = items.skip(half).toList();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              for (final item in left) Expanded(child: _MobileNavTile(item: item)),
              if (createRoute != null) Expanded(child: _CreateButton(route: createRoute!)),
              for (final item in right) Expanded(child: _MobileNavTile(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavTile extends StatelessWidget {
  const _MobileNavTile({required this.item});

  final ShellNavItem item;

  @override
  Widget build(BuildContext context) {
    final active = _isActive(context, item);
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: () => context.go(item.route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? item.activeIcon : item.icon, size: 24, color: color),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.route});

  final String route;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(route),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 3),
          const Text(
            'Create',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
