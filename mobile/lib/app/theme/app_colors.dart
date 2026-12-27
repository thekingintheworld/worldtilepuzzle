import 'package:flutter/material.dart';

/// Colors from docs/design/mobile/DESIGN_SYSTEM.md (same names as the
/// Stitch/Tailwind tokens in the design HTML files).
///
/// Shared by every screen. The full app theme (Kantumruy Pro font, text
/// styles, ThemeData) is part of the "Khmer font + app theme" task.
abstract final class AppColors {
  static const primary = Color(0xFF8B1E1E);
  static const onPrimary = Color(0xFFF8F1E3);
  static const primaryContainer = Color(0xFFFFDAD6);
  static const onPrimaryContainer = Color(0xFF410003);

  static const accent = Color(0xFFC9A227);
  static const onAccent = Color(0xFF241A00);
  static const goldSurface = Color(0xFFFFEFCE);
  static const onGoldSurface = Color(0xFF3D2E00);

  static const surface = Color(0xFFF8F1E3);
  static const onSurface = Color(0xFF3B2A1A);
  static const surfaceContainerLowest = Color(0xFFFFFDF8);
  static const surfaceContainerLow = Color(0xFFF3E9D6);
  static const surfaceContainer = Color(0xFFEDE0C8);
  static const surfaceContainerHigh = Color(0xFFE4D3B5);
  static const onSurfaceVariant = Color(0xFF705A47);
  static const outline = Color(0xFF9E9488);
  static const outlineVariant = Color(0xFFD4C5AE);

  static const success = Color(0xFF2E7D5B);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFBEFFDB);
  static const onSuccessContainer = Color(0xFF002113);

  static const error = Color(0xFFC0392B);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFEDEA);
  static const onErrorContainer = Color(0xFF410000);

  static const iceSurface = Color(0xFFE3F3FF);
  static const onIceSurface = Color(0xFF003549);
  static const iceBorder = Color(0xFF7AB2D2);

  static const lockedSurface = Color(0xFFDDD5C7);
  static const onLockedSurface = Color(0xFF5C5349);
}
