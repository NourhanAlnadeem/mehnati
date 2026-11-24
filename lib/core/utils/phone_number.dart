/// Helpers for Palestinian mobile numbers (+970).
///
/// People type numbers in many ways: "0599 123 456", "599123456",
/// "+970599123456" or even with Arabic-Indic digits "٠٥٩٩...".
/// [normalizePalestinianPhone] turns all of them into one standard form
/// called E.164 ("+970599123456"), which Firebase requires.
abstract final class PhoneNumber {
  static const String countryCode = '+970';

  /// Converts Arabic-Indic digits (٠-٩) to Latin digits (0-9).
  static String _latinDigits(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final char in input.split('')) {
      final index = arabic.indexOf(char);
      buffer.write(index >= 0 ? '$index' : char);
    }
    return buffer.toString();
  }

  /// Returns the number in E.164 form ("+970599123456"),
  /// or null when it is not a valid Palestinian mobile number.
  ///
  /// A valid local mobile number is 9 digits starting with 5,
  /// for example 599123456 (Jawwal) or 569123456 (Ooredoo).
  static String? normalizePalestinianPhone(String input) {
    // Keep digits only: removes spaces, dashes and the "+" sign.
    var digits = _latinDigits(input).replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.startsWith('970')) {
      digits = digits.substring(3); // remove country code
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1); // remove local leading zero
    }

    final isValid = digits.length == 9 && digits.startsWith('5');
    return isValid ? '$countryCode$digits' : null;
  }

  /// Formats "+970599123456" as "+970 59 912 3456" for display.
  static String format(String e164) {
    if (!e164.startsWith(countryCode) || e164.length != 13) return e164;
    final local = e164.substring(4); // 599123456
    return '$countryCode ${local.substring(0, 2)} ${local.substring(2, 5)} ${local.substring(5)}';
  }
}
