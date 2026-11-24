import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/consent_checkbox.dart';
import '../../legal/data/legal_texts.dart';
import '../../legal/presentation/legal_page_screen.dart';
import '../data/auth_service.dart';
import '../../../core/widgets/app_logo.dart';
import 'otp_screen.dart';

/// "Enter your phone number" (Figma Common 3).
///
/// A StatefulWidget because the screen changes while the user works with
/// it: the error message and the loading spinner.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _phoneController = TextEditingController();
  String? _error;
  bool _isLoading = false;

  /// The user must tick the consent box before we send any SMS.
  bool _accepted = false;

  void _openLegal(LegalDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LegalPageScreen(document: document)),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final phone = PhoneNumber.normalizePalestinianPhone(_phoneController.text);
    if (phone == null) {
      setState(() => _error = AppStrings.phoneInvalid);
      return;
    }

    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      final result = await widget.authService.sendCode(phone);
      if (!mounted) return; // the screen may have closed while we waited
      if (result case CodeSent(:final verificationId, :final resendToken)) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpScreen(
              authService: widget.authService,
              phoneE164: phone,
              verificationId: verificationId,
              resendToken: resendToken,
            ),
          ),
        );
      }
      // AutoVerified: the user is signed in; AuthGate switches screens itself.
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            const SizedBox(height: AppSpacing.xxl),
            const Center(child: AppLogo(size: 72)),
            const SizedBox(height: AppSpacing.xl),
            Text(
              AppStrings.phoneTitle,
              style: AppTextStyles.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.phoneSubtitle,
              style: AppTextStyles.secondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: AppStrings.phoneLabel,
              controller: _phoneController,
              hint: AppStrings.phoneHint,
              prefixText: '${PhoneNumber.countryCode} ',
              errorText: _error,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              autofocus: true,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩ ]')),
                LengthLimitingTextInputFormatter(12),
              ],
              onSubmitted: (_) => _sendCode(),
            ),
            const SizedBox(height: AppSpacing.md),
            ConsentCheckbox(
              value: _accepted,
              onChanged: (value) => setState(() => _accepted = value),
              onOpenTerms: () => _openLegal(LegalTexts.terms),
              onOpenPrivacy: () => _openLegal(LegalTexts.privacy),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: _isLoading ? AppStrings.sendingCode : AppStrings.sendCode,
              isLoading: _isLoading,
              // Disabled (grey) until the user accepts the terms.
              onPressed: _accepted ? _sendCode : null,
            ),
          ],
        ),
      ),
    );
  }
}
