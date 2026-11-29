import 'package:flutter/material.dart';

abstract final class FinanceBaseColors {
  static const primary = Color(0xFF696CFF);
  static const primaryEmphasis = Color(0xFFA5A7FF);
  static const lightBackground = Color(0xFFF5F5F9);
  static const lightPanel = Color(0xFFFFFFFF);
  static const lightText = Color(0xFF384551);
  static const lightMutedText = Color(0xFF646E78);
  static const lightBorder = Color(0xFFE4E6E8);
  static const darkBackground = Color(0xFF2B2C40);
  static const darkPanel = Color(0xFF2F3349);
  static const darkRaised = Color(0xFF434F5B);
  static const darkText = Color(0xFFBDC1C5);
  static const darkMutedText = Color(0xFFA5A9BB);
  static const darkBorder = Color(0xFF4E5965);
  static const error = Color(0xFFFF3E1D);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const radius = 12.0;
}

abstract final class FinanceBaseTheme {
  static final light = _buildTheme(Brightness.light);
  static final dark = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final colors =
        ColorScheme.fromSeed(
          seedColor: FinanceBaseColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: FinanceBaseColors.primary,
          onPrimary: Colors.white,
          secondary: isDark
              ? FinanceBaseColors.primaryEmphasis
              : const Color(0xFF8592A3),
          surface: isDark
              ? FinanceBaseColors.darkBackground
              : FinanceBaseColors.lightBackground,
          onSurface: isDark
              ? FinanceBaseColors.darkText
              : FinanceBaseColors.lightText,
          onSurfaceVariant: isDark
              ? FinanceBaseColors.darkMutedText
              : FinanceBaseColors.lightMutedText,
          outline: isDark ? const Color(0xFF646E78) : const Color(0xFFBDC1C5),
          outlineVariant: isDark
              ? FinanceBaseColors.darkBorder
              : FinanceBaseColors.lightBorder,
          error: FinanceBaseColors.error,
          surfaceContainerLowest: isDark
              ? FinanceBaseColors.darkBackground
              : FinanceBaseColors.lightBackground,
          surfaceContainerLow: isDark
              ? FinanceBaseColors.darkPanel
              : FinanceBaseColors.lightPanel,
          surfaceContainer: isDark
              ? FinanceBaseColors.darkRaised
              : FinanceBaseColors.lightPanel,
        );

    return base.copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainerLow,
        indicatorColor: colors.secondaryContainer,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
      ),
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? FinanceBaseColors.darkPanel
            : FinanceBaseColors.lightPanel,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          backgroundColor: FinanceBaseColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
        ),
      ),
    );
  }
}
