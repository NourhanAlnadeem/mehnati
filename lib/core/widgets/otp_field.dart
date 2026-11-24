import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Six boxes for the verification code (Figma "OTP", changed from 4 to 6
/// because Firebase codes are always 6 digits).
///
/// How it works: there is ONE real but invisible TextField that receives
/// the typing. The six boxes only *draw* its text. This keeps paste and
/// Android SMS auto-fill working, which is hard with six separate fields.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.onChanged,
    this.length = 6,
    this.hasError = false,
  });

  final ValueChanged<String> onChanged;
  final int length;
  final bool hasError;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Redraw the boxes whenever the text or the focus changes.
    _controller.addListener(() => setState(() {}));
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    // Controllers and focus nodes must be released when the widget goes away.
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;

    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Stack(
        children: [
          // The invisible field that really receives the keyboard input.
          Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: widget.length,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: widget.onChanged,
            ),
          ),
          // The six visible boxes. Digits read left-to-right like a number.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < widget.length; i++) _box(i, code),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(int index, String code) {
    final digit = index < code.length ? code[index] : '';
    final isCurrent = _focusNode.hasFocus && index == code.length;

    final borderColor = widget.hasError
        ? AppColors.error
        : isCurrent
            ? AppColors.primary
            : AppColors.inputBorder;

    return Container(
      width: 46,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor, width: isCurrent ? 2 : 1),
      ),
      child: Text(digit, style: AppTextStyles.headline),
    );
  }
}
