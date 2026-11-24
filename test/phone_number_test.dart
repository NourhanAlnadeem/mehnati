import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/core/utils/phone_number.dart';

void main() {
  group('normalizePalestinianPhone', () {
    test('accepts the common ways people type a number', () {
      const expected = '+970599123456';
      expect(PhoneNumber.normalizePalestinianPhone('0599123456'), expected);
      expect(PhoneNumber.normalizePalestinianPhone('599123456'), expected);
      expect(PhoneNumber.normalizePalestinianPhone('+970599123456'), expected);
      expect(
        PhoneNumber.normalizePalestinianPhone('00970599123456'.substring(2)),
        expected,
      );
      expect(PhoneNumber.normalizePalestinianPhone('059 912-3456'), expected);
      expect(PhoneNumber.normalizePalestinianPhone('٠٥٩٩١٢٣٤٥٦'), expected);
    });

    test('accepts Ooredoo (056) numbers', () {
      expect(
        PhoneNumber.normalizePalestinianPhone('0569123456'),
        '+970569123456',
      );
    });

    test('rejects numbers that are too short, too long or not mobile', () {
      expect(PhoneNumber.normalizePalestinianPhone(''), isNull);
      expect(PhoneNumber.normalizePalestinianPhone('05991234'), isNull);
      expect(PhoneNumber.normalizePalestinianPhone('05991234567'), isNull);
      expect(
        PhoneNumber.normalizePalestinianPhone('082123456'),
        isNull,
      ); // landline
    });
  });

  test('format shows the number with spaces', () {
    expect(PhoneNumber.format('+970599123456'), '+970 59 912 3456');
  });
}
