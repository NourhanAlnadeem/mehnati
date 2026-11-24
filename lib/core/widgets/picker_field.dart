import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A field that looks like an input but opens another screen when tapped
/// (Figma "اختيار من قائمة" with a small down arrow).
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.text,
    required this.hint,
    required this.onTap,
    this.error,
  });

  final String? text;
  final String hint;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        decoration: InputDecoration(
          errorText: error,
          suffixIcon: const Icon(
            Icons.arrow_drop_down,
            color: AppColors.textMuted,
          ),
        ),
        child: Text(
          text ?? hint,
          style: AppTextStyles.body.copyWith(
            color: text == null ? AppColors.textMuted : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
