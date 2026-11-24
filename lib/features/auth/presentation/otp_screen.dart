import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/otp_field.dart';
import '../data/auth_service.dart';

/// "Verification code" (Figma Common 4, with 6 boxes instead of 4).
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.authService,
    required this.phoneE164,
    required this.verificationId,
    this.resendToken,
  });

  final AuthService authService;
  final String phoneE164;
  final String verificationId;
  final int? resendToken;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _resendSeconds = 60;

  late String _verificationId = widget.verificationId;
  late int? _resendToken = widget.resendToken;

  String _code = '';
  String? _error;
  bool _isVerifying = false;
  bool _isResending = false;

  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel(); // always stop timers, or they keep running in memory
    super.dispose();
  }

  /// Counts down from 60 so the user cannot ask for many SMS in a row.
  void _startTimer() {
    _timer?.cancel();
    // No setState here: in initState the screen is not drawn yet, and after
    // a resend the caller's setState redraws it anyway.
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft--);
    });
  }

  Future<void> _verify() async {
    if (_code.length != 6) return;
    setState(() {
      _error = null;
      _isVerifying = true;
    });
    try {
      await widget.authService.verifyCode(verificationId: _verificationId, code: _code);
      if (!mounted) return;
      // Signed in: go back to the first screen; AuthGate shows the next step.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _error = null;
      _isResending = true;
    });
    try {
      final result = await widget.authService.sendCode(widget.phoneE164, resendToken: _resendToken);
      if (result case CodeSent(:final verificationId, :final resendToken)) {
        _verificationId = verificationId;
        _resendToken = resendToken;
      }
      _startTimer();
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  String get _timerText {
    final seconds = _secondsLeft.toString().padLeft(2, '0');
    return '${AppStrings.resendIn} 00:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.otpTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.otpSubtitle, style: AppTextStyles.secondary),
            const SizedBox(height: AppSpacing.xs),
            Text(
              PhoneNumber.format(widget.phoneE164),
              style: AppTextStyles.title,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: AppSpacing.xl),
            OtpField(
              hasError: _error != null,
              onChanged: (value) {
                setState(() => _code = value);
                if (value.length == 6) _verify(); // check as soon as 6 digits are typed
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: _secondsLeft > 0
                  ? Text(_timerText, style: AppTextStyles.caption)
                  : TextButton(
                      onPressed: _isResending ? null : _resend,
                      child: const Text(AppStrings.resend),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _isVerifying ? AppStrings.verifying : AppStrings.verify,
              isLoading: _isVerifying,
              onPressed: _code.length == 6 ? _verify : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.changeNumber),
            ),
          ],
        ),
      ),
    );
  }
}
