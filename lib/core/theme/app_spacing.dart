/// Spacing and corner radius values (Figma "DS 03 Spacing Radius").
///
/// Using fixed steps keeps every screen consistent.
/// TODO(design): confirm the exact steps against DS 03.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Default horizontal padding of a screen.
  static const double screenPadding = 20;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}
