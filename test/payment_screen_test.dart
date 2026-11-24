import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/core/constants/app_strings.dart';
import 'package:mehnati/features/payment/presentation/payment_screens.dart';

void main() {
  testWidgets('payment shows the amount, cash only, and completes on confirm', (tester) async {
    var paid = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (_) =>
                PaymentScreen(providerName: 'محمد', amount: 120, onPaid: () => paid = true),
          ),
        ),
      ),
    );

    expect(find.text('120 ₪'), findsOneWidget);
    expect(find.text(AppStrings.payCash), findsOneWidget);

    // Card and wallet are shown but disabled («قريبًا»).
    final card = tester.widget<ListTile>(
      find.ancestor(of: find.text(AppStrings.payCard), matching: find.byType(ListTile)),
    );
    expect(card.enabled, isFalse);

    await tester.tap(find.text(AppStrings.paidAndConfirm));
    await tester.pumpAndSettle();
    expect(paid, isTrue);
  });
}
