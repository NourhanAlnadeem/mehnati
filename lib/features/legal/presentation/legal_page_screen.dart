import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/legal_texts.dart';

/// Shows the Terms of Use or the Privacy Policy inside the app.
class LegalPageScreen extends StatelessWidget {
  const LegalPageScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(document.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(document.updated, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.lg),
          // "for" inside a list builds one block per section.
          for (final section in document.sections) ...[
            Text(section.title, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.xs),
            Text(section.body, style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}
