import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static DialogThemeData _dialogs(WorkspaceColors colors) => DialogThemeData(
    backgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(color: colors.border),
    ),
    actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
  );

  static ThemeData get lightTheme {
    const palette = WorkspaceColors(true);
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: palette.primary).copyWith(
        primary: palette.primary,
        surface: palette.surface,
        onSurface: palette.textPrimary,
      ),
      scaffoldBackgroundColor: palette.background,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return base.copyWith(
      dialogTheme: _dialogs(palette),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: TextStyle(color: palette.textMuted),
        border: _inputBorder(palette.border),
        enabledBorder: _inputBorder(palette.border),
        focusedBorder: _inputBorder(palette.primary, width: 2),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          minimumSize: const Size(0, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: shape,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
          onError: AppColors.background,
          outline: AppColors.border,
          outlineVariant: AppColors.divider,
          surfaceContainerHigh: AppColors.surfaceElevated,
        );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Roboto',
    );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),

      // Shared page header. Gradient headers will use a shared widget.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.headerEnd,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: AppColors.primary, size: 24),
      ),

      // Login, registration, catch, and profile fields.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(color: AppColors.primary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        errorStyle: const TextStyle(color: AppColors.error),
        errorMaxLines: 3,
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.primary, width: 2),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 2),
        disabledBorder: _inputBorder(AppColors.divider),
      ),

      // Main actions: Log In, Publish Catch, and Save Changes.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.disabledBackground,
          disabledForegroundColor: AppColors.disabledForeground,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: roundedShape,
          textStyle: const TextStyle(
            inherit: false,
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Secondary actions.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          disabledForegroundColor: AppColors.disabledForeground,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppColors.border),
          shape: roundedShape,
          textStyle: const TextStyle(
            inherit: false,
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(
            inherit: false,
            fontFamily: 'Roboto',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      iconTheme: const IconThemeData(color: AppColors.icon, size: 24),

      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),

      // Brief feedback after publishing, saving, or deleting.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          fontFamily: 'Roboto',
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
        actionTextColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: roundedShape,
      ),

      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: Color(0x5532B0F3),
        selectionHandleColor: AppColors.primary,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }

  // Only authenticated web pages use the ocean palette.
  static ThemeData get workspaceDark {
    final base = darkTheme;
    const panel = Color(0xff11293b);
    const field = Color(0xff0c2235);
    const edge = Color(0xff335a70);
    const divider = Color(0xff25465d);
    const raised = Color(0xff183e55);
    const selected = Color(0xff115669);
    const aqua = Color(0xff74e3e4);
    const hover = Color(0x2269e5ed);
    final scheme = base.colorScheme.copyWith(
      surface: panel,
      surfaceContainerLowest: field,
      surfaceContainerLow: panel,
      surfaceContainer: panel,
      surfaceContainerHigh: raised,
      surfaceContainerHighest: raised,
      outline: edge,
      outlineVariant: divider,
      secondaryContainer: selected,
      onSecondaryContainer: Colors.white,
    );
    return base.copyWith(
      dialogTheme: _dialogs(const WorkspaceColors(false)),
      colorScheme: scheme,
      canvasColor: panel,
      cardColor: panel,
      hoverColor: hover,
      focusColor: const Color(0x3369e5ed),
      dividerTheme: base.dividerTheme.copyWith(color: divider),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: field,
        hoverColor: hover,
        border: _inputBorder(edge),
        enabledBorder: _inputBorder(edge),
        focusedBorder: _inputBorder(aqua, width: 2),
        disabledBorder: _inputBorder(divider),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: panel,
        selectedColor: selected,
        secondarySelectedColor: selected,
        checkmarkColor: aqua,
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color:
                states.contains(WidgetState.selected) ||
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)
                ? aqua
                : edge,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? aqua : raised,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? field
              : const Color(0xffb1d4e5),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(edge),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: base.outlinedButtonTheme.style!.copyWith(
          side: WidgetStateBorderSide.resolveWith(
            (states) => BorderSide(
              color:
                  states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused)
                  ? aqua
                  : edge,
            ),
          ),
          overlayColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.any(
                  (state) =>
                      state == WidgetState.hovered ||
                      state == WidgetState.focused ||
                      state == WidgetState.pressed,
                )
                ? hover
                : null,
          ),
        ),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(backgroundColor: raised),
      popupMenuTheme: const PopupMenuThemeData(
        color: panel,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
