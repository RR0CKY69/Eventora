import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Handles the Android hardware back button inside a shell:
/// - from a nested location it returns to [homeRoute],
/// - on [homeRoute] it asks for a second press ("Press back again to exit").
///
/// iOS keeps its native swipe-back gesture (no interception), and on web the
/// browser history is left untouched.
class BackGuard extends ConsumerStatefulWidget {
  const BackGuard({super.key, required this.homeRoute, required this.child});

  final String homeRoute;
  final Widget child;

  @override
  ConsumerState<BackGuard> createState() => _BackGuardState();
}

class _BackGuardState extends ConsumerState<BackGuard> {
  DateTime? _lastBackPress;

  bool get _enabled =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return widget.child;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final path = GoRouterState.of(context).uri.path;
        if (path != widget.homeRoute) {
          context.go(widget.homeRoute);
          return;
        }

        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBackPress = now;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit Eventora.'),
              duration: Duration(seconds: 2),
            ),
          );
      },
      child: widget.child,
    );
  }
}
