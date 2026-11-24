import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mehnati/core/theme/app_theme.dart';
import 'package:mehnati/features/theme_preview/theme_preview_screen.dart';

void main() {
  testWidgets('Theme preview shows Arabic title and main button', (
    tester,
  ) async {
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

    // The button is at the bottom of a scrolling list, so scroll to it first.
    // The text field also contains a Scrollable, so we name the list's one.
    await tester.scrollUntilVisible(
      find.text('زر رئيسي'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('زر رئيسي'), findsOneWidget);
  });
}
