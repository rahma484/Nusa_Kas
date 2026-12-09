import 'package:flutter/material.dart';

/// Palet warna NusaKas (tema terang, teal lembut ala referensi).
class AppColors {
  static const Color ink = Color(0xFF0F2F3A);
  static const Color inkSoft = Color(0xFF55747E);
  static const Color teal = Color(0xFF3F8B9B);
  static const Color tealDeep = Color(0xFF2A6573);
  static const Color tealLight = Color(0xFFBFE3E8);
  static const Color mint = Color(0xFFCDEFE3);
  static const Color peach = Color(0xFFF7CDB5);
  static const Color lavender = Color(0xFFD9D4F5);
  static const Color cream = Color(0xFFFFF6E6);
  static const Color pemasukan = Color(0xFF1F9D7A);
  static const Color pengeluaran = Color(0xFFE0655B);
}

class AppTheme {
  static ThemeData get light {
    final skema = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: Brightness.light,
    );
    final dasar = ThemeData(useMaterial3: true, colorScheme: skema);
    return dasar.copyWith(
      textTheme: dasar.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
