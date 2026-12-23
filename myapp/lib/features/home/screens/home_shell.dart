import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/back_guard.dart';
import '../../auth/providers/auth_providers.dart';

/// Responsive shell for the student experience.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.child});

  final Widget child;

  static const _primaryItems = [
    ShellNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Discover',
      route: '/discover',
    ),
    ShellNavItem(
      icon: Icons.confirmation_number_outlined,
      activeIcon: Icons.confirmation_number_rounded,
      label: 'My Tickets',
      route: '/tickets',
    ),
    ShellNavItem(
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
      label: 'Clubs',
      route: '/clubs',
    ),
    ShellNavItem(
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'Saved',
      route: '/saved',
    ),
    ShellNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      route: '/profile',
    ),
  ];

  static const _mobileItems = [
    ShellNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      route: '/discover',
    ),
    ShellNavItem(
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
      label: 'Events',
      route: '/events',
    ),
    ShellNavItem(
      icon: Icons.confirmation_number_outlined,
      activeIcon: Icons.confirmation_number_rounded,
      label: 'Tickets',
      route: '/tickets',
    ),
    ShellNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      route: '/profile',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final organizer = user?.isOrganizer ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1080;

        if (!wide) {
          return BackGuard(
            homeRoute: '/discover',
            child: Scaffold(
              body: SafeArea(bottom: false, child: child),
              bottomNavigationBar: AppMobileNav(
                items: _mobileItems,
                createRoute: organizer ? '/organizer/events/new' : null,
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                AppSidebar(
                  items: _primaryItems,
                  secondaryLabel: organizer ? 'Organizer' : null,
                  secondaryItems: organizer
                      ? const [
                          ShellNavItem(
                            icon: Icons.dashboard_outlined,
                            activeIcon: Icons.dashboard_rounded,
                            label: 'Dashboard',
                            route: '/organizer/dashboard',
                          ),
                        ]
                      : const [],
                ),
                Expanded(
                  child: Column(
                    children: [
                      const AppTopBar(),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
