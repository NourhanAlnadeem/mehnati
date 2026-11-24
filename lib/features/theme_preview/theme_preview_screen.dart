import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Day 1 temporary screen: a live preview of colors, fonts, a button and a
/// text field, to check the theme against Figma on a real phone.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  static const _swatches = <(String, Color)>[
    ('primary', AppColors.primary),
    ('primaryDeep', AppColors.primaryDeep),
    ('accent', AppColors.accent),
    ('background', AppColors.background),
    ('surfaceMuted', AppColors.surfaceMuted),
    ('divider', AppColors.divider),
    ('textMuted', AppColors.textMuted),
    ('success', AppColors.success),
    ('warning', AppColors.warning),
    ('error', AppColors.error),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text('اطلب حرفيك بسهولة', style: AppTextStyles.display),
          const SizedBox(height: AppSpacing.sm),
          Text(AppStrings.appTagline, style: AppTextStyles.secondary),
          const SizedBox(height: AppSpacing.xl),

          Text('الخطوط', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Text('display 24/35', style: AppTextStyles.display),
          Text('headline 20/29', style: AppTextStyles.headline),
          Text('title 17/25', style: AppTextStyles.title),
          Text('body 15/22 نص أساسي', style: AppTextStyles.body),
          Text('secondary 14/20 نص ثانوي', style: AppTextStyles.secondary),
          Text('caption 13/19 ملاحظة صغيرة', style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xl),

          Text('الألوان', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (name, color) in _swatches) _ColorChip(name: name, color: color),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const TextField(
            decoration: InputDecoration(hintText: 'مثال على حقل إدخال'),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: () {},
            child: const Text('زر رئيسي'),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: () {},
            child: const Text('زر ثانوي'),
          ),
          const SizedBox(height: AppSpacing.md),
          const ElevatedButton(
            onPressed: null, // null = disabled
            child: Text('زر معطّل'),
          ),
        ],
      ),
    );
  }
}

/// A small box showing one color and its token name.
class _ColorChip extends StatelessWidget {
  const _ColorChip({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.divider),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(name, style: AppTextStyles.caption),
      ],
    );
  }
}
