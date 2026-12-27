// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Mau dung chung cua app (lay tu ban mau).
abstract final class AppColors {
  static const Color cobalt = Color(0xFF263DDF); // xanh chinh
  static const Color coral = Color(0xFFFF785B); // cam, nut chinh
  static const Color ivory = Color(0xFFFFF5E3); // nen man hinh
  static const Color card = Color(0xFFFFFDF9); // nen the
  static const Color ink = Color(0xFF17256F); // chu chinh
  static const Color textSecondary = Color(0xFF2D3D8E);
  static const Color textMuted = Color(0xFF44518F);
  static const Color primarySoft = Color(0xFFE8ECFF);
  static const Color divider = Color(0xFFD7DDF5);
  static const Color border = Color(0xFF6B78B4);
  static const Color success = Color(0xFF166534);
  static const Color error = Color(0xFFB91C1C);
}

abstract final class AppTheme {
  static ThemeData build() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.cobalt,
      onPrimary: AppColors.ivory,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.coral,
      onSecondary: AppColors.ink,
      surface: AppColors.ivory,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerHigh: AppColors.card,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.border,
      outlineVariant: AppColors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(15)),
          borderSide: BorderSide(color: AppColors.border, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.cobalt,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.ivory
                : AppColors.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: states.contains(WidgetState.selected)
                ? AppColors.ink
                : AppColors.textMuted,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(
          color: AppColors.ivory,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.cobalt,
      ),
    );
  }
}
