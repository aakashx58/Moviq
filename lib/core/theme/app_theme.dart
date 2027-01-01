import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_font_weights.dart';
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
      error: AppColors.danger,
      onError: AppColors.commonWhite,
      outline: AppColors.outline,
    ),
  );

  static ThemeData get light => _build(
    brightness: Brightness.light,
    tokens: MoviqColors.light,
    scheme: const ColorScheme.light(
      primary: AppColors.brandDeep,
      secondary: AppColors.brand,
      onSecondary: AppColors.ink,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightTextPrimary,
      error: AppColors.danger,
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
            fontWeight: AppFontWeights.bold,
            height: 1.15,
            letterSpacing: -0.9,
            color: tokens.textPrimary,
          ),
          titleLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: AppFontWeights.bold,
            letterSpacing: -0.4,
            color: tokens.textPrimary,
          ),
          titleMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: AppFontWeights.semiBold,
            color: tokens.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: AppFontWeights.medium,
            height: 1.45,
            color: tokens.textSecondary,
          ),
          bodySmall: TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: AppFontWeights.medium,
            height: 1.4,
            color: tokens.textMuted,
          ),
          labelLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: AppFontWeights.semiBold,
            color: tokens.textPrimary,
          ),
        );

    return base.copyWith(
      platform: TargetPlatform.iOS,
      textTheme: textTheme,
      primaryColor: tokens.brand,
      dividerColor: tokens.outline,
      iconTheme: IconThemeData(color: tokens.textPrimary),

      // Dialog theme
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.dialogSurface,
        surfaceTintColor: AppColors.commonTransparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: tokens.dialogBorder),
        ),
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: AppFontWeights.bold,
          letterSpacing: -0.3,
          color: tokens.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: AppFontWeights.medium,
          color: tokens.textSecondary,
        ),
      ),

      // Card theme
      cardTheme: CardThemeData(
        color: tokens.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: tokens.outline),
        ),
      ),

      // Material button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.brand,
          foregroundColor: tokens.primaryButtonForeground,
          elevation: 0,
          shadowColor: AppColors.commonTransparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14.5,
            fontWeight: AppFontWeights.semiBold,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.secondaryButtonForeground,
          side: BorderSide(color: tokens.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14.5,
            fontWeight: AppFontWeights.semiBold,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.brand,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: AppFontWeights.semiBold,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.brand,
          foregroundColor: tokens.onBrand,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14.5,
            fontWeight: AppFontWeights.semiBold,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: tokens.surfaceElevated,
          foregroundColor: tokens.textPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.all(12),
        ),
      ),

      appBarTheme: AppBarThemeData(
        backgroundColor: tokens.background,
        surfaceTintColor: AppColors.commonTransparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: tokens.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: AppFontWeights.semiBold,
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

      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.toggleActive;
          }
          return tokens.toggleInactive;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.toggleActive.withValues(alpha: 0.5);
          }
          return tokens.toggleInactive.withValues(alpha: 0.3);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.toggleActive;
          }
          return tokens.outline;
        }),
        thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(Icons.check_rounded, size: 18, color: tokens.onBrand);
          }
          return null;
        }),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: tokens.surface,
        hintStyle: TextStyle(
          color: tokens.textMuted,
          fontSize: 14,
          fontWeight: AppFontWeights.medium,
        ),
        errorStyle: const TextStyle(
          color: AppColors.danger,
          fontSize: 12,
          fontWeight: AppFontWeights.medium,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _border(tokens.outline),
        enabledBorder: _border(tokens.outline),
        focusedBorder: _border(tokens.brand, width: 1.6),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger, width: 1.6),
      ),

      // Bottom sheet theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.dialogSurface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: tokens.dialogBorder),
        ),
        elevation: 0,
        modalBackgroundColor: tokens.dialogSurface,
      ),

      // Snack bar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: AppFontWeights.medium,
          color: tokens.textPrimary,
        ),
        actionTextColor: tokens.brand,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: tokens.outline),
        ),
        elevation: 0,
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
