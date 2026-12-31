import 'package:flutter/material.dart';

/// Shared colors for the FishCon web interface.
class AppColors {
  const AppColors._();

  // Page, navigation, and dialog surfaces.
  static const Color background = Color(0xFF091B30);
  static const Color navbarBackground = Color(0xFF071A2A);
  static const Color surface = Color(0xFF11293B);
  static const Color surfaceElevated = Color(0xFF183E55);
  static const Color inputBackground = Color(0xFF0C2235);

  // FishCon's navy and blue identity.
  static const Color headerStart = Color(0xFF092363);
  static const Color headerEnd = Color(0xFF041333);
  static const Color primary = Color(0xFF32B0F3);
  static const Color primaryHover = Color(0xFF63C4F7);
  static const Color primaryPressed = Color(0xFF2297D5);
  static const Color selectedBackground = Color(0xFF11485E);

  static const aqua = Color(0xff74e3e4);

  // Text.
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFBED3E1);
  static const Color textMuted = Color(0xFF98B4C6);
  static const Color textOnPrimary = Color(0xFF041333);

  // Borders, dividers, and form states.
  static const Color border = Color(0xFF335A70);
  static const Color divider = Color(0xFF25465D);
  static const Color focusBorder = primary;
  static const Color error = Color(0xFFFF8A8A);
  static const Color success = Color(0xFF79D69A);
  static const Color warning = Color(0xFFF0C36A);

  // Darkens the landing page behind an open authentication dialog.
  // The background blur will be applied separately by the dialog widget.
  static const Color modalBarrier = Color(0x99000000);
}

/// Public pages follow the nearest Theme, including captured dialog themes.
extension LandingContext on BuildContext {
  LandingColors get landing =>
      LandingColors(Theme.of(this).brightness == Brightness.light);
}

class LandingColors {
  const LandingColors(this.light);
  final bool light;
  Color get background =>
      light ? const Color(0xfff6fafc) : AppColors.background;
  Color get navbarBackground =>
      light ? Colors.white : AppColors.navbarBackground;
  Color get surface => light ? Colors.white : AppColors.surface;
  Color get surfaceElevated =>
      light ? const Color(0xffe5f6fa) : AppColors.surfaceElevated;
  Color get inputBackground =>
      light ? const Color(0xfff3f9fd) : AppColors.inputBackground;
  Color get primary => light ? const Color(0xff006889) : AppColors.primary;
  Color get primaryHover =>
      light ? const Color(0xff005774) : AppColors.primaryHover;
  Color get primaryPressed =>
      light ? const Color(0xff004457) : AppColors.primaryPressed;
  Color get selectedBackground =>
      light ? const Color(0xffd2f2f6) : AppColors.selectedBackground;
  Color get aqua => light ? const Color(0xff006871) : AppColors.aqua;
  Color get textPrimary =>
      light ? const Color(0xff102e43) : AppColors.textPrimary;
  Color get textSecondary =>
      light ? const Color(0xff34566b) : AppColors.textSecondary;
  Color get textMuted => light ? const Color(0xff49657a) : AppColors.textMuted;
  Color get textOnPrimary => light ? Colors.white : AppColors.textOnPrimary;
  Color get border => light ? const Color(0xff96b6c8) : AppColors.border;
  Color get divider => light ? const Color(0xffc8dee9) : AppColors.divider;
  Color get error => light ? const Color(0xffab2035) : AppColors.error;
  Color get success => light ? const Color(0xff006747) : AppColors.success;
  Color get shore => light ? const Color(0xffd8f3f5) : const Color(0xff103747);
  Color get sea => light ? const Color(0xffeaf6fa) : const Color(0xff0c263a);
}
