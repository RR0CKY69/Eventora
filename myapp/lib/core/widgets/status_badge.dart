import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum BadgeTone { purple, mint, amber, red, grey }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.tone = BadgeTone.purple});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      BadgeTone.purple => (AppColors.lavender, AppColors.primary),
      BadgeTone.mint => (AppColors.mintSoft, const Color(0xFF0E9F6E)),
      BadgeTone.amber => (const Color(0xFFFFF4E0), const Color(0xFFB7791F)),
      BadgeTone.red => (const Color(0xFFFDECEC), AppColors.danger),
      BadgeTone.grey => (const Color(0xFFF0EEF6), AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
