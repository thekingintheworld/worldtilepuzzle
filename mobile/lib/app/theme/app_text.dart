import 'package:flutter/widgets.dart';

/// Text sizes from docs/design/mobile/DESIGN_SYSTEM.md (same names as the
/// design tokens: headline-lg, title-md, label-sm ...).
///
/// No font family here: the app theme sets Kantumruy Pro for everything
/// ("Khmer font + app theme" task). Add a color with `.copyWith(color: ...)`.
abstract final class AppText {
  static const displayLg = TextStyle(
    fontSize: 36,
    height: 44 / 36,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
  );
  static const displayLgMobile = TextStyle(
    fontSize: 28,
    height: 36 / 28,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w700,
  );
  static const headlineLg = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
  );
  static const headlineMd = TextStyle(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
  );
  static const titleMd = TextStyle(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );
  static const tileLg = TextStyle(
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w700,
  );
  static const bodyMd = TextStyle(
    fontSize: 14,
    height: 21 / 14,
    fontWeight: FontWeight.w400,
  );
  static const labelLg = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
  );
  static const labelSm = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
  );

  /// Numbers that line up (scores, "18 / 36").
  static const tabular = [FontFeature.tabularFigures()];
}
