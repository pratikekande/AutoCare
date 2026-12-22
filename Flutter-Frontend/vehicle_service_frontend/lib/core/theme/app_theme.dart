import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const _radius6 = BorderRadius.all(Radius.circular(6));
  static const _radius8 = BorderRadius.all(Radius.circular(8));

  static ButtonStyle _filled(Color bg, Color hover, Color fg) => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return bg.withValues(alpha: 0.6);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return hover;
          }
          return bg;
        }),
        foregroundColor: WidgetStatePropertyAll(fg),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: _radius6)),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 14)),
      );

  static ButtonStyle get primaryButton =>
      _filled(AppColors.primary, AppColors.primaryDark, Colors.white);
  static ButtonStyle get dangerButton =>
      _filled(AppColors.danger, AppColors.dangerDark, Colors.white);
  static ButtonStyle get secondaryButton =>
      _filled(AppColors.secondary, AppColors.secondaryDark, AppColors.textBody);

  static ThemeData get light {
    const inputBorder = OutlineInputBorder(
      borderRadius: _radius6,
      borderSide: BorderSide(color: AppColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
        primary: AppColors.primary,
        error: AppColors.danger,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: AppColors.textBody,
            displayColor: AppColors.textHeading,
          ),
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: _radius6,
          borderSide: BorderSide(color: AppColors.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: _radius6,
          borderSide: BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: _radius6,
          borderSide: BorderSide(color: AppColors.danger),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: Color(0x14000000),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: _radius8),
      ),
    );
  }
}
