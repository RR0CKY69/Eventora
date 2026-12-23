import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.hint = 'Search events, clubs, topics',
    this.onChanged,
    this.controller,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        fillColor: AppColors.surface,
      ),
    );
  }
}
