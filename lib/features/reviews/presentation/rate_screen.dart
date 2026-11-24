import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../profile/domain/user_profile.dart';
import '../../requests/domain/service_request.dart';

/// "قيّم الحرفي": 1–5 stars and an optional comment, after the work is done.
/// Stars use the orange accent, which the design system reserves for stars.
class RateScreen extends StatefulWidget {
  const RateScreen({super.key, required this.request, required this.customer});

  final ServiceRequest request;
  final UserProfile customer;

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  int _stars = 0;
  final _comment = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      // Rating needs the internet: the average must be computed from the
      // latest server value, so we wait for the server here.
      await AppServices.reviews.submit(
        requestId: widget.request.id,
        providerId: widget.request.providerId,
        customerId: widget.customer.uid,
        customerName: widget.customer.name,
        stars: _stars,
        comment: _comment.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      setState(
        () => _error = 'تعذّر إرسال التقييم. تحقّق من الاتصال وحاول مجددًا.',
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قيّم الحرفي')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  Text(
                    widget.request.providerName,
                    style: AppTextStyles.headline,
                  ),
                  Text('كيف كانت تجربتك؟', style: AppTextStyles.secondary),
                  const SizedBox(height: AppSpacing.xl),
                  Directionality(
                    // Stars fill from left to right like everywhere else.
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                            iconSize: 44,
                            onPressed: () => setState(() => _stars = i),
                            icon: Icon(
                              i <= _stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    label: 'تعليقك (اختياري)',
                    controller: _comment,
                    hint: 'مثال: تعامل ممتاز وعمل نظيف وسريع',
                    maxLines: 3,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _error!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: 'إرسال التقييم',
                isLoading: _sending,
                onPressed: _stars == 0 ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
