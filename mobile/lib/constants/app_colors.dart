import 'package:flutter/material.dart';

/// Base colors for dark surfaces and brand artwork.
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

extension FishConPalette on BuildContext {
  WorkspaceColors get fishColors => WorkspaceColors(
    Theme.of(this).brightness == Brightness.light,
    Theme.of(this).colorScheme,
  );
}

class WorkspaceColors {
  const WorkspaceColors(this.light, [this.scheme]);
  final ColorScheme? scheme;
  final bool light;
  Color get background =>
      light ? const Color(0xffeef6fa) : AppColors.background;
  Color get surface =>
      light ? const Color(0xffffffff) : scheme?.surface ?? AppColors.surface;
  Color get surfaceElevated => light
      ? const Color(0xffe3eff6)
      : scheme?.surfaceContainerHigh ?? AppColors.surfaceElevated;
  Color get primary => light ? const Color(0xff006487) : AppColors.primary;
  Color get onPrimary => light ? const Color(0xffffffff) : AppColors.onPrimary;
  Color get selectedBackground =>
      light ? const Color(0xffd9f1fc) : AppColors.selectedBackground;
  Color get textPrimary =>
      light ? const Color(0xff102b40) : AppColors.textPrimary;
  Color get textSecondary =>
      light ? const Color(0xff354f62) : AppColors.textSecondary;
  Color get textMuted => light ? const Color(0xff496275) : AppColors.textMuted;
  Color get border =>
      light ? const Color(0xffb8cdd9) : scheme?.outline ?? AppColors.border;
  Color get divider => light
      ? const Color(0xffc7dae5)
      : scheme?.outlineVariant ?? AppColors.divider;
  Color get success => light ? const Color(0xff09683e) : AppColors.success;
  Color get warning => light ? const Color(0xff915000) : AppColors.warning;
  Color get error => light ? const Color(0xffae2733) : AppColors.error;
  Color get disabledForeground =>
      light ? const Color(0xff637888) : AppColors.disabledForeground;
}
