import 'package:material_ui/material_ui.dart';

import '../../features/events/models/event.dart';
import '../theme/app_colors.dart';
import '../theme/category_style.dart';

/// Event artwork: the real cover image when available, otherwise a generated
/// category poster so the UI never shows a broken/empty image.
class EventCover extends StatelessWidget {
  const EventCover({
    super.key,
    required this.event,
    this.height = 160,
    this.borderRadius = BorderRadius.zero,
  });

  final Event event;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = event.coverUrl;
    final Widget child;
    if (url != null && url.isNotEmpty) {
      child = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => CategoryPoster(category: event.category),
        loadingBuilder: (context, image, progress) {
          if (progress == null) return image;
          return const ColoredBox(
            color: AppColors.lavender,
            child: Center(child: CircularProgressIndicator()),
          );
        },
      );
    } else {
      child = CategoryPoster(category: event.category);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(height: height, width: double.infinity, child: child),
    );
  }
}

/// Decorative poster used when an event has no cover image (and on tickets).
class CategoryPoster extends StatelessWidget {
  const CategoryPoster({super.key, required this.category, this.height});

  final String category;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category);
    final accent = Color.lerp(style.color, AppColors.navy, 0.35)!;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, accent],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -60,
              child: _Glow(
                color: style.color.withValues(alpha: 0.45),
                size: 220,
              ),
            ),
            Positioned(
              left: -60,
              bottom: -80,
              child: _Glow(
                color: AppColors.secondary.withValues(alpha: 0.35),
                size: 240,
              ),
            ),
            Positioned(
              right: 20,
              bottom: 14,
              child: Icon(
                style.icon,
                size: 72,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            Positioned(
              left: 16,
              top: 14,
              child: Text(
                style.label.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  letterSpacing: 2,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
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
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
