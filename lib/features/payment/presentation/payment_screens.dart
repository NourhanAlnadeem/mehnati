import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';

/// The payment methods the app knows. Only cash works for now: electronic
/// payment needs a merchant account and is limited in Gaza.
const _methods = [
  (Icons.payments_outlined, AppStrings.payCash, AppStrings.payCashSub, true),
  (Icons.credit_card, AppStrings.payCard, AppStrings.comingSoon, false),
  (Icons.account_balance_wallet_outlined, AppStrings.payWallet, AppStrings.comingSoon, false),
];

/// «الدفع» (Figma: «تؤكد الإنجاز وتدفع»): the agreed amount and the
/// method, then one button that records the cash payment and completes
/// the request.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({
    super.key,
    required this.providerName,
    required this.amount,
    required this.onPaid,
  });

  final String providerName;
  final int? amount;

  /// Moves the request to «completed» (the caller also notifies).
  final VoidCallback onPaid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.payment)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.amountDue, style: AppTextStyles.caption),
                              Text(providerName, style: AppTextStyles.title),
                            ],
                          ),
                        ),
                        Text(
                          amount == null ? '—' : '$amount ₪',
                          style: AppTextStyles.headline.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(AppStrings.paymentMethods, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  const _MethodsList(selectable: true),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(AppStrings.paymentNote, style: AppTextStyles.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: AppStrings.paidAndConfirm,
                onPressed: () {
                  onPaid();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «وسائل الدفع» from Account (Figma Common 11).
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.paymentMethods)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(AppStrings.paymentMethodsNote, style: AppTextStyles.secondary),
          const SizedBox(height: AppSpacing.md),
          const _MethodsList(selectable: false),
        ],
      ),
    );
  }
}

class _MethodsList extends StatelessWidget {
  const _MethodsList({required this.selectable});

  /// On the payment screen cash shows as the chosen method.
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (icon, title, subtitle, enabled) in _methods)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: enabled && selectable ? AppColors.primary : AppColors.divider,
                width: enabled && selectable ? 2 : 1,
              ),
            ),
            child: ListTile(
              enabled: enabled,
              leading: Icon(icon, color: enabled ? AppColors.primary : AppColors.textMuted),
              title: Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Text(subtitle, style: AppTextStyles.caption),
              trailing: enabled && selectable
                  ? const Icon(Icons.radio_button_checked, color: AppColors.primary)
                  : (enabled ? null : const Icon(Icons.lock_outline, size: 18)),
            ),
          ),
      ],
    );
  }
}
