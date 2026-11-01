import 'package:flutter/material.dart';

/// Shared colors for FishCon's fixed dark theme.
class AppColors {
  AppColors._();

  // Main surfaces.
  static const Color background = Color(0xFF181818);
  static const Color surface = Color(0xFF242424);
  static const Color surfaceElevated = Color(0xFF2D2D2D);

  // Navy header gradient.
  static const Color headerStart = Color(0xFF092363);
  static const Color headerEnd = Color(0xFF041333);

  // Brand and interactive elements.
  static const Color primary = Color(0xFF32B0F3);
  static const Color onPrimary = Color(0xFF041333);
  static const Color selectedBackground = Color(0xFF1C3042);

  // Text and icons.
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFB8C0CC);
  static const Color textMuted = Color(0xFF929BA8);
  static const Color icon = primary;

  // Borders and form fields.
  static const Color border = Color(0xFF454545);
  static const Color divider = Color(0xFF383838);
  static const Color inputBackground = Color(0xFF202020);

  // Status indicators: always paired with a text label.
  static const Color success = Color(0xFF79D69A);
  static const Color warning = Color(0xFFF0C36A);
  static const Color error = Color(0xFFFF8A8A);
  static const Color info = primary;

  // Disabled controls.
  static const Color disabledBackground = Color(0xFF343434);
  static const Color disabledForeground = Color(0xFF929BA8);
}