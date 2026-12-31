import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shared visual styles for the FishCon web interface.
class AppTheme {
  const AppTheme._();

  static final ThemeData darkTheme = _build(const LandingColors(false));
  static final ThemeData lightTheme = _build(const LandingColors(true));

  static ThemeData _build(LandingColors colors) {
    final brightness = colors.light ? Brightness.light : Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.textOnPrimary,
        secondary: colors.primary,
        onSecondary: colors.textOnPrimary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        error: colors.error,
        onError: colors.background,
        outline: colors.border,
        outlineVariant: colors.divider,
      ),
    );

    final textTheme = base.textTheme
        .copyWith(
          displayLarge: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -1.6,
          ),
          displayMedium: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            height: 1.12,
            letterSpacing: -1,
          ),
          headlineLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.6,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          bodyLarge: TextStyle(fontSize: 18, height: 1.6),
          bodyMedium: TextStyle(fontSize: 16, height: 1.5),
          bodySmall: TextStyle(
            color: colors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
          labelLarge: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        )
        .apply(
          fontFamily: 'Roboto',
          bodyColor: colors.textPrimary,
          displayColor: colors.textPrimary,
        );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return base.copyWith(
      textTheme: textTheme,
      dividerColor: colors.divider,
      iconTheme: IconThemeData(color: colors.textSecondary, size: 22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: Color(0x6632B0F3),
        selectionHandleColor: colors.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              foregroundColor: colors.textOnPrimary,
              backgroundColor: colors.primary,
              disabledForegroundColor: colors.textMuted,
              disabledBackgroundColor: colors.surfaceElevated,
              minimumSize: const Size(64, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: buttonShape,
              textStyle: textTheme.labelLarge,
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith<Color?>((
                states,
              ) {
                if (states.contains(WidgetState.disabled)) {
                  return colors.surfaceElevated;
                }

                if (states.contains(WidgetState.pressed)) {
                  return colors.primaryPressed;
                }

                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)) {
                  return colors.primaryHover;
                }

                return colors.primary;
              }),
              side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
                if (!states.contains(WidgetState.disabled) &&
                    states.contains(WidgetState.focused)) {
                  return BorderSide(color: colors.textPrimary, width: 2);
                }

                return BorderSide.none;
              }),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              disabledForegroundColor: colors.textMuted,
              side: BorderSide(color: colors.border),
              minimumSize: const Size(64, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: buttonShape,
              textStyle: textTheme.labelLarge,
            ).copyWith(
              side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
                if (!states.contains(WidgetState.disabled) &&
                    states.contains(WidgetState.focused)) {
                  return BorderSide(color: colors.primary, width: 2);
                }

                return BorderSide(color: colors.border);
              }),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.textMuted,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.inputBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        labelStyle: TextStyle(color: colors.textSecondary, fontSize: 16),
        floatingLabelStyle: TextStyle(color: colors.primary, fontSize: 14),
        hintStyle: TextStyle(color: colors.textMuted, fontSize: 16),
        helperStyle: TextStyle(
          color: colors.textSecondary,
          fontSize: 13,
          height: 1.4,
        ),
        helperMaxLines: 3,
        errorStyle: TextStyle(color: colors.error, fontSize: 13, height: 1.4),
        errorMaxLines: 3,
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        border: _fieldBorder(colors.border),
        enabledBorder: _fieldBorder(colors.border),
        focusedBorder: _fieldBorder(colors.primary, width: 2),
        errorBorder: _fieldBorder(colors.error),
        focusedErrorBorder: _fieldBorder(colors.error, width: 2),
        disabledBorder: _fieldBorder(colors.divider),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
        titleTextStyle: textTheme.headlineMedium,
        contentTextStyle: textTheme.bodyMedium,
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: colors.background,
        headerForegroundColor: colors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 24,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: colors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
