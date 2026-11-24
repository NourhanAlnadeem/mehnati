import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/core/utils/arabic_text.dart';

void main() {
  test('different spellings of the same word match', () {
    expect(arabicContains('كهربائي', 'كهربائى'), isTrue); // ي / ى
    expect(arabicContains('صيانة أجهزة', 'صيانه'), isTrue); // ة / ه
    expect(arabicContains('أحمد الحلو', 'احمد'), isTrue); // أ / ا
    expect(arabicContains('مِهنتي', 'مهنتي'), isTrue); // diacritics
  });

  test('empty query matches everything, unrelated text does not', () {
    expect(arabicContains('سباكة', ''), isTrue);
    expect(arabicContains('سباكة', 'نجارة'), isFalse);
  });
}
