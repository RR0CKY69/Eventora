import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/category_style.dart';

/// Selectable filter pill (or a static badge when [onTap] is null).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
  });

  final String category;
  final bool selected;
  final VoidCallback? onTap;

  CategoryStyle get _style => category == 'all'
      ? const CategoryStyle(
          label: 'All',
          icon: Icons.grid_view_rounded,
          color: AppColors.primary,
          soft: AppColors.lavender,
        )
      : CategoryStyle.of(category);

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final background = selected ? AppColors.primary : AppColors.surface;
    final foreground = selected ? Colors.white : AppColors.textPrimary;
    final iconColor = selected ? Colors.white : AppColors.textSecondary;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(style.icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(
                style.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Static pastel badge used on event cards and details.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: style.color,
        ),
      ),
    );
  }
}
