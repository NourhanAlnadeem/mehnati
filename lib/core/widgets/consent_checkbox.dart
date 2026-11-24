import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// "☐ I agree to the [Terms of Use] and the [Privacy Policy]".
///
/// The two underlined parts are links. Tapping the box or the plain text
/// toggles the check; tapping a link opens its page instead.
class ConsentCheckbox extends StatefulWidget {
  const ConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;

  @override
  State<ConsentCheckbox> createState() => _ConsentCheckboxState();
}

class _ConsentCheckboxState extends State<ConsentCheckbox> {
  // A recognizer makes part of a text tappable. Like controllers,
  // recognizers must be disposed when the widget is removed.
  late final _termsTap = TapGestureRecognizer()..onTap = widget.onOpenTerms;
  late final _privacyTap = TapGestureRecognizer()..onTap = widget.onOpenPrivacy;

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = AppTextStyles.secondary.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );

    return InkWell(
      onTap: () => widget.onChanged(!widget.value),
      child: Row(
        children: [
          Checkbox(
            value: widget.value,
            activeColor: AppColors.primary,
            onChanged: (checked) => widget.onChanged(checked ?? false),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.secondary,
                children: [
                  const TextSpan(text: 'أوافق على '),
                  TextSpan(
                    text: 'شروط الاستخدام',
                    style: link,
                    recognizer: _termsTap,
                  ),
                  const TextSpan(text: ' و'),
                  TextSpan(
                    text: 'سياسة الخصوصية',
                    style: link,
                    recognizer: _privacyTap,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
