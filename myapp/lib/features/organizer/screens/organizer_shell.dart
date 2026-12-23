import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/back_guard.dart';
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
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
      label: 'Attendees',
      route: '/organizer/attendees',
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
          return BackGuard(
            homeRoute: '/organizer/dashboard',
            child: Scaffold(
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.bolt_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Eventora',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          if (user != null) ProfileMenu(user: user),
                        ],
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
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
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Row(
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
          ),
        );
      },
    );
  }
}
