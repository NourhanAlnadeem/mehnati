/// Spacing and corner radius values, from Figma "DS 03 Spacing Radius".
///
/// Spacing steps are multiples of 4. Using fixed steps keeps every
/// screen consistent.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Screen side margin (Figma: 16).
  static const double screenPadding = 16;

  /// Gap between cards (Figma: 12).
  static const double betweenCards = 12;

  /// Padding inside a card (Figma: 12–16).
  static const double cardPadding = 16;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Tags, chips and badges are fully rounded in the design.
  static const double pill = 999;
}
