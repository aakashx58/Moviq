import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Moviq theme — clean, minimal and dark-first (matches the UI reference).
abstract final class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        tokens: MoviqColors.dark,
        scheme: const ColorScheme.dark(
          primary: AppColors.brand,
          onPrimary: AppColors.ink,
          secondary: AppColors.brandLight,
          onSecondary: AppColors.ink,
          surface: AppColors.background,
          onSurface: AppColors.textPrimary,
          error: AppColors.danger,
          onError: Colors.white,
          outline: AppColors.outline,
        ),
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        tokens: MoviqColors.light,
        scheme: const ColorScheme.light(
          primary: AppColors.brandDeep,
          onPrimary: Colors.white,
          secondary: AppColors.brand,
          onSecondary: AppColors.ink,
          surface: AppColors.lightBackground,
          onSurface: AppColors.lightTextPrimary,
          error: AppColors.danger,
          onError: Colors.white,
          outline: AppColors.lightOutline,
        ),
      );

  static ThemeData _build({
    required Brightness brightness,
    required MoviqColors tokens,
    required ColorScheme scheme,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: fontFamily,
          bodyColor: tokens.textPrimary,
          displayColor: tokens.textPrimary,
        )
        .copyWith(
          headlineMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.9,
            color: tokens.textPrimary,
          ),
          titleLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: tokens.textPrimary,
          ),
          titleMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: tokens.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: tokens.textSecondary,
          ),
          bodySmall: TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: tokens.textMuted,
          ),
          labelLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: tokens.textPrimary,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      primaryColor: tokens.brand,
      dividerColor: tokens.outline,
      iconTheme: IconThemeData(color: tokens.textPrimary),
      appBarTheme: AppBarThemeData(
        backgroundColor: tokens.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: tokens.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: tokens.textPrimary,
        ),
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.brand,
        selectionColor: tokens.brand.withValues(alpha: 0.3),
        selectionHandleColor: tokens.brand,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: tokens.surface,
        hintStyle: TextStyle(
          color: tokens.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        errorStyle: const TextStyle(
          color: AppColors.danger,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _border(tokens.outline),
        enabledBorder: _border(tokens.outline),
        focusedBorder: _border(tokens.brand, width: 1.6),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger, width: 1.6),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
