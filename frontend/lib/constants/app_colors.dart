import 'package:flutter/material.dart';

/// Shared colors for the FishCon web interface.
class AppColors {
  const AppColors._();

  // Page, navigation, and dialog surfaces.
  static const Color background = Color(0xFF181818);
  static const Color navbarBackground = Color(0xFF111111);
  static const Color surface = Color(0xFF242424);
  static const Color surfaceElevated = Color(0xFF2D2D2D);
  static const Color inputBackground = Color(0xFF202020);

  // FishCon's navy and blue identity.
  static const Color headerStart = Color(0xFF092363);
  static const Color headerEnd = Color(0xFF041333);
  static const Color primary = Color(0xFF32B0F3);
  static const Color primaryHover = Color(0xFF63C4F7);
  static const Color primaryPressed = Color(0xFF2297D5);
  static const Color selectedBackground = Color(0xFF1C3042);

  // Text.
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFB8C0CC);
  static const Color textMuted = Color(0xFF929BA8);
  static const Color textOnPrimary = Color(0xFF041333);

  // Borders, dividers, and form states.
  static const Color border = Color(0xFF454545);
  static const Color divider = Color(0xFF383838);
  static const Color focusBorder = primary;
  static const Color error = Color(0xFFFF8A8A);
  static const Color success = Color(0xFF79D69A);
  static const Color warning = Color(0xFFF0C36A);

  // Layer these over the hero photograph, from left to right.
  static const Color heroOverlayStart = Color(0xF2041333);
  static const Color heroOverlayMiddle = Color(0xB3092363);
  static const Color heroOverlayEnd = Color(0x00041333);

  // Darkens the landing page behind an open authentication dialog.
  // The background blur will be applied separately by the dialog widget.
  static const Color modalBarrier = Color(0x99000000);
}