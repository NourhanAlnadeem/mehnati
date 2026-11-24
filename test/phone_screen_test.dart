import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mehnati/core/theme/app_theme.dart';
import 'package:mehnati/features/auth/data/auth_service.dart';
import 'package:mehnati/features/auth/presentation/phone_screen.dart';

void main() {
  Future<void> pumpPhoneScreen(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: PhoneScreen(authService: AuthService()),
        ),
      ),
    );
  }

  ElevatedButton sendButton(WidgetTester tester) =>
      tester.widget<ElevatedButton>(find.byType(ElevatedButton));

  testWidgets('send button stays disabled until the terms are accepted', (
    tester,
  ) async {
    await pumpPhoneScreen(tester);

    // At first: not accepted -> disabled (onPressed is null).
    expect(sendButton(tester).onPressed, isNull);

    // Tick the consent checkbox -> enabled.
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('tapping the terms link opens the terms page', (tester) async {
    await pumpPhoneScreen(tester);

    // Tap exactly on the link words, not on the middle of the sentence.
    await tester.tapOnText(find.textRange.ofSubstring('شروط الاستخدام'));
    await tester.pumpAndSettle();

    expect(find.text('ما هو مِهنتي؟'), findsOneWidget);
  });
}
