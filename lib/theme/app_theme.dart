import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get accessibleTheme => _buildTheme(AppPalette.light);
  static ThemeData get lightTheme => _buildTheme(AppPalette.light);
  static ThemeData get darkTheme => _buildTheme(AppPalette.dark);

  static ThemeData _buildTheme(AppPalette p) {
    final isDark = p.brightness == Brightness.dark;
    final colorScheme = isDark
        ? ColorScheme.dark(
            primary: p.primary,
            onPrimary: Colors.white,
            primaryContainer: p.primarySoftBg,
            onPrimaryContainer: p.primaryDark,
            secondary: p.messengerAccent,
            onSecondary: const Color(0xFF0B1120),
            error: p.sosRed,
            onError: Colors.white,
            surface: p.cardBg,
            onSurface: p.textPrimary,
            onSurfaceVariant: p.textSecondary,
            outline: p.borderSubtle,
            outlineVariant: p.divider,
          )
        : ColorScheme.light(
            primary: p.primary,
            onPrimary: Colors.white,
            primaryContainer: p.primarySoftBg,
            onPrimaryContainer: p.primaryDark,
            secondary: p.messengerAccent,
            onSecondary: Colors.white,
            error: p.sosRed,
            onError: Colors.white,
            surface: p.cardBg,
            onSurface: p.textPrimary,
            onSurfaceVariant: p.textSecondary,
            outline: p.borderSubtle,
            outlineVariant: p.divider,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.scaffoldBg,
      extensions: <ThemeExtension<dynamic>>[p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.scaffoldBg,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: p.textPrimary,
        ),
        iconTheme: IconThemeData(color: p.textPrimary, size: 26),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.cardBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.primarySoftBg,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
            color: selected ? p.primaryDark : p.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 26,
            color: selected ? p.primaryDark : p.textSecondary,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 58),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.cardBg,
          foregroundColor: p.textPrimary,
          minimumSize: const Size(0, 56),
          side: BorderSide(color: p.borderSubtle, width: 1.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF60A5FA) : p.primary,
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: p.textSecondary,
        ),
        hintStyle: TextStyle(
          fontSize: 16,
          color: p.textMuted,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderSubtle, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF60A5FA) : p.primary,
            width: 2.5,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderSubtle, width: 1.8),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.divider,
        thickness: 1.2,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.cardBg,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: p.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontSize: 17,
          color: p.textSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.borderSubtle, width: 1.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
        }),
      ),
    );
  }
}