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
