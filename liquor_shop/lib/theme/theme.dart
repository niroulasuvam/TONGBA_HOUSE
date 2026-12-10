import 'package:flutter/material.dart';

/// App-wide palette, matching the splash screen's navy + gold look.
/// The splash screen itself (splash_view.dart) is intentionally left
/// hardcoded and untouched — everything else pulls from here so the
/// whole app reads as one consistent identity.
class AppTheme {
  static const Color primaryColor = Color(0xFFD4AF37); // Splash gold
  static const Color onPrimary = darkBackground; // Text/icons on top of gold buttons

  static const Color darkBackground = Color(0xFF0F172A); // Splash gradient edge
  static const Color darkSurface = Color(0xFF1A2B4C); // Splash gradient center / cards
  static const Color darkFieldFill = Color(0xFF223252); // Input fields
  static const Color darkBorder = Color(0xFF2D3B5C); // Dividers / outlines

  static const Color textPrimary = Colors.white;
  static const Color textMuted = Color(0xFF94A3B8); // Slate, readable on navy

  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);

  // Deprecated aliases kept only so any leftover references don't break;
  // new code should use the names above.
  static const Color darkNavy = darkBackground;
  static const Color lightGray = darkFieldFill;
  static const Color textGray = textMuted;

  static ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      primaryColor: primaryColor,
      fontFamily: 'Poppins',
      cardColor: darkSurface,
      dividerColor: darkBorder,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        onPrimary: onPrimary,
        surface: darkSurface,
        onSurface: textPrimary,
        error: error,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textPrimary),
        bodySmall: TextStyle(color: textMuted),
        titleLarge: TextStyle(color: textPrimary),
        titleMedium: TextStyle(color: textPrimary),
        titleSmall: TextStyle(color: textPrimary),
      ),
      iconTheme: const IconThemeData(color: textPrimary),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(color: textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: darkBorder),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkFieldFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textMuted),
      ),
      cardTheme: const CardThemeData(color: darkSurface),
      dialogTheme: const DialogThemeData(backgroundColor: darkSurface),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: darkSurface),
      snackBarTheme: const SnackBarThemeData(backgroundColor: darkSurface, contentTextStyle: TextStyle(color: textPrimary)),
      dividerTheme: const DividerThemeData(color: darkBorder),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSurface,
        selectedItemColor: primaryColor,
        unselectedItemColor: textMuted,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryColor),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : textMuted,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : Colors.transparent,
        ),
      ),
    );
  }

  // The whole app always uses this single navy+gold look (per the splash
  // screen), regardless of the system/user light-vs-dark preference — so
  // both theme slots point at the same ThemeData.
  static final ThemeData lightTheme = _buildTheme();
  static final ThemeData darkTheme = _buildTheme();
}
