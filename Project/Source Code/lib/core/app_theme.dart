import 'package:flutter/material.dart';

/// Colour palette (inspired by the colourful "Spring Welcome" reference).
/// Change a colour here and the whole app follows.
class AppColors {
  static const cyan = Color(0xFF00C8E6);
  static const cyanDark = Color(0xFF009DB8); // better contrast for white text
  static const purple = Color(0xFF9B51E0);
  static const lilac = Color(0xFFC27DFF);
  static const red = Color(0xFFFF4A27);
  static const orange = Color(0xFFFF9A00);
  static const green = Color(0xFF00A65A);
  static const lightGreen = Color(0xFF92D57E);
  static const yellow = Color(0xFFFFC800);
  static const magenta = Color(0xFFE91E9E);
  static const cream = Color(0xFFFCFDE8);
  static const mint = Color(0xFFCFF3EA);
  static const ink = Color(0xFF17303F);

  /// Colours used (in turn) for cards, bars and tiles. All work with white text.
  static const cardColors = [cyanDark, purple, red, green, magenta, orange];
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.purple).copyWith(
    primary: AppColors.purple,
    onPrimary: Colors.white,
    secondary: AppColors.cyanDark,
    onSecondary: Colors.white,
    tertiary: AppColors.red,
    onTertiary: Colors.white,
    surface: AppColors.cream,
    onSurface: AppColors.ink,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Nunito');
  final text = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c, width: w),
      );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.ink,
      titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.mint, width: 2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border(AppColors.mint, 2),
      enabledBorder: border(AppColors.mint, 2),
      focusedBorder: border(AppColors.purple, 2.5),
      errorBorder: border(AppColors.red, 2),
      focusedErrorBorder: border(AppColors.red, 2.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.purple, width: 2),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.red,
      foregroundColor: Colors.white,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
  );
}
