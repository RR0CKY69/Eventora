import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Icon + palette for an event category, used by chips, badges and covers.
class CategoryStyle {
  const CategoryStyle({
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color soft;

  static CategoryStyle of(String category) {
    return switch (category.toLowerCase()) {
      'tech' => const CategoryStyle(
          label: 'Tech',
          icon: Icons.code_rounded,
          color: AppColors.primary,
          soft: AppColors.lavender,
        ),
      'social' => const CategoryStyle(
          label: 'Social',
          icon: Icons.groups_rounded,
          color: Color(0xFF12B886),
          soft: AppColors.mintSoft,
        ),
      'career' => const CategoryStyle(
          label: 'Career',
          icon: Icons.work_outline_rounded,
          color: Color(0xFF3B82F6),
          soft: Color(0xFFE8F1FF),
        ),
      'academic' => const CategoryStyle(
          label: 'Academic',
          icon: Icons.school_outlined,
          color: Color(0xFF0EA5A4),
          soft: Color(0xFFE6FAF9),
        ),
      'sports' => const CategoryStyle(
          label: 'Sports',
          icon: Icons.sports_soccer_rounded,
          color: Color(0xFFF59E0B),
          soft: Color(0xFFFFF4E0),
        ),
      'music' => const CategoryStyle(
          label: 'Music',
          icon: Icons.music_note_rounded,
          color: Color(0xFFEC4899),
          soft: Color(0xFFFDE8F3),
        ),
      _ => const CategoryStyle(
          label: 'Other',
          icon: Icons.auto_awesome_rounded,
          color: AppColors.textSecondary,
          soft: Color(0xFFF0EEF6),
        ),
    };
  }

  static const all = [
    'tech',
    'social',
    'career',
    'academic',
    'sports',
    'music',
    'other',
  ];
}
