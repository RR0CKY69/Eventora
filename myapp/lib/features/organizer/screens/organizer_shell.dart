import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_shell.dart';
import '../../auth/providers/auth_providers.dart';

/// Responsive shell for the organizer dashboard.
class OrganizerShell extends ConsumerWidget {
  const OrganizerShell({super.key, required this.child});

  final Widget child;

  static const _items = [
    ShellNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Dashboard',
      route: '/organizer/dashboard',
    ),
    ShellNavItem(
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
      label: 'My Events',
      route: '/organizer/events',
    ),
    ShellNavItem(
      icon: Icons.add_circle_outline_rounded,
      activeIcon: Icons.add_circle_rounded,
      label: 'Create Event',
      route: '/organizer/events/new',
      exact: true,
    ),
    ShellNavItem(
      icon: Icons.qr_code_scanner_rounded,
      activeIcon: Icons.qr_code_scanner_rounded,
      label: 'Check-in',
      route: '/organizer/checkin',
    ),
    ShellNavItem(
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
      label: 'Analytics',
      route: '/organizer/analytics',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1080;

        if (!wide) {
          return Scaffold(
            body: child,
            bottomNavigationBar: AppMobileNav(
              items: const [
                ShellNavItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  route: '/organizer/dashboard',
                ),
                ShellNavItem(
                  icon: Icons.event_outlined,
                  activeIcon: Icons.event_rounded,
                  label: 'Events',
                  route: '/organizer/events',
                ),
                ShellNavItem(
                  icon: Icons.qr_code_scanner_rounded,
                  activeIcon: Icons.qr_code_scanner_rounded,
                  label: 'Check-in',
                  route: '/organizer/checkin',
                ),
                ShellNavItem(
                  icon: Icons.insights_outlined,
                  activeIcon: Icons.insights_rounded,
                  label: 'Analytics',
                  route: '/organizer/analytics',
                ),
              ],
              createRoute: '/organizer/events/new',
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              AppSidebar(
                items: _items,
                footer: user == null
                    ? null
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppAvatar(name: user.name, size: 36),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Organizer',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.5),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => context.go('/discover'),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 16,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Switch to Student',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.7),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                showTagline: false,
              ),
              Expanded(
                child: Column(
                  children: [
                    const AppTopBar(showSearch: false),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
