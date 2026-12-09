import 'package:flutter/material.dart';

class AppColors {
  static const Color biru = Color(0xFF1E6FE0);
  static const Color biruTua = Color(0xFF0D3B8C);
  static const Color kuning = Color(0xFFFFC21A);
  static const Color krem = Color(0xFFFFF6D6);
  static const Color tinta = Color(0xFF10264F);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.biru).copyWith(
    primary: AppColors.biru,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFD7E6FF),
    onPrimaryContainer: AppColors.biruTua,
    secondary: AppColors.kuning,
    onSecondary: AppColors.tinta,
    secondaryContainer: const Color(0xFFFFE8A3),
    onSecondaryContainer: AppColors.tinta,
  );

  final bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.krem,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.biru,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFFE08A), width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.kuning,
        foregroundColor: AppColors.tinta,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        shape: bentuk,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.biru,
        side: const BorderSide(color: AppColors.biru, width: 2),
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: bentuk,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.kuning,
      foregroundColor: AppColors.tinta,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.kuning,
        selectedForegroundColor: AppColors.tinta,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF9DBFF2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF9DBFF2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.biru, width: 2),
      ),
    ),
  );
}