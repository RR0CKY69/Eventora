import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Pulsing skeleton placeholder.
class LoadingState extends StatefulWidget {
  const LoadingState({
    super.key,
    this.height = 120,
    this.width = double.infinity,
    this.borderRadius = 16,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: AppColors.lavender,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    );
  }
}

/// Skeleton grid used while events load.
class EventGridSkeleton extends StatelessWidget {
  const EventGridSkeleton({super.key, this.columns = 3});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < 640
            ? 1
            : constraints.maxWidth < 1000
                ? 2
                : columns;
        final spacing = 16.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(
            cols * 2,
            (index) => SizedBox(
              width: itemWidth,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoadingState(height: 140),
                  SizedBox(height: 10),
                  LoadingState(height: 18, width: 200),
                  SizedBox(height: 8),
                  LoadingState(height: 12, width: 140),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
