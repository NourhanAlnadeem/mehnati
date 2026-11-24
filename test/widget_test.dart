import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mehnati/core/theme/app_theme.dart';
import 'package:mehnati/features/theme_preview/theme_preview_screen.dart';

void main() {
  testWidgets('Theme preview shows Arabic title and main button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: ThemePreviewScreen(),
        ),
      ),
    );

    expect(find.text('اطلب حرفيك بسهولة'), findsOneWidget);
    expect(find.text('زر رئيسي'), findsOneWidget);
  });
}
