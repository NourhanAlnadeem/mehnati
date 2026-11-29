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

  test('offers are counted with Arabic grammar', () {
    expect(ArabicText.offersCount(1), 'عرض واحد');
    expect(ArabicText.offersCount(2), 'عرضان');
    expect(ArabicText.offersCount(5), '5 عروض');
    expect(ArabicText.offersCount(11), '11 عرضًا');
  });

  test('search results are counted with Arabic grammar', () {
    expect(ArabicText.resultsCount(1), 'نتيجة واحدة');
    expect(ArabicText.resultsCount(2), 'نتيجتان');
    expect(ArabicText.resultsCount(7), '7 نتائج');
  });
}
