import 'package:flutter/material.dart';

/// The Mehnati logo.
///
/// - Normal: teal square with a white letter (assets/images/logo.png).
/// - On dark/teal backgrounds (the splash): white square with a teal
///   letter (assets/images/logo_white.png), as in Figma Common 1.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.onDarkBackground = false});

  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        onDarkBackground
            ? 'assets/images/logo_white.png'
            : 'assets/images/logo.png',
        width: size,
        height: size,
        semanticLabel: 'شعار مهنتي', // read aloud by screen readers
      ),
    );
  }
}
