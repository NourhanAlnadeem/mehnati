/// Makes Arabic text comparable for search.
///
/// People type the same word in different ways: "كهربائى" or "كهربائي",
/// "صيانة" or "صيانه", "أحمد" or "احمد", with or without diacritics.
/// [normalizeArabic] turns all of them into one form, so a search
/// matches what the user meant.
String normalizeArabic(String input) {
  return input
      .toLowerCase()
      // Remove diacritics (tashkeel) and the tatweel stretch character.
      .replaceAll(RegExp('[ً-ْـ]'), '')
      // Alef variants -> plain alef.
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      // Alef maqsura -> yaa, taa marbuta -> haa.
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      // Hamza on waw / yaa -> plain letter.
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .trim();
}

/// True when [text] contains [query], ignoring Arabic spelling variants.
bool arabicContains(String text, String query) {
  final q = normalizeArabic(query);
  return q.isEmpty || normalizeArabic(text).contains(q);
}

/// Counts in Arabic follow special rules: 1 «عرض واحد», 2 «عرضان»,
/// 3–10 «3 عروض», 11 and more «11 عرضًا».
abstract final class ArabicText {
  static String resultsCount(int n) {
    if (n == 0) return 'لا نتائج';
    if (n == 1) return 'نتيجة واحدة';
    if (n == 2) return 'نتيجتان';
    final lastTwo = n % 100;
    if (lastTwo >= 3 && lastTwo <= 10) return '$n نتائج';
    return '$n نتيجة';
  }

  static String offersCount(int n) {
    if (n == 0) return 'لا عروض';
    if (n == 1) return 'عرض واحد';
    if (n == 2) return 'عرضان';
    final lastTwo = n % 100;
    if (lastTwo >= 3 && lastTwo <= 10) return '$n عروض';
    return '$n عرضًا';
  }
}
