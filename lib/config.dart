import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0D0D1A);
  static const cardBackground = Color(0xFF1A1A2E);
  static const purple = Color(0xFF7B2FBE);
  static const gold = Color(0xFFFFD700);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB0B0B0);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.gold,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: AppColors.gold),
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.purple,
        secondary: AppColors.gold,
        surface: AppColors.cardBackground,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardBackground,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.purple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
    );
  }
}

class CategoryInfo {
  final String id;
  final String label;
  final String emoji;
  final int cardCount;

  const CategoryInfo({
    required this.id,
    required this.label,
    required this.emoji,
    required this.cardCount,
  });
}

const List<CategoryInfo> categories = [
  CategoryInfo(id: 'daily', label: '오늘의 운세', emoji: '\u{1F52E}', cardCount: 1),
  CategoryInfo(id: 'love', label: '연애/썸', emoji: '\u{1F495}', cardCount: 3),
  CategoryInfo(id: 'career', label: '진로/취업', emoji: '\u{1F4BC}', cardCount: 3),
  CategoryInfo(id: 'money', label: '금전운', emoji: '\u{1F4B0}', cardCount: 1),
  CategoryInfo(id: 'general', label: '종합', emoji: '\u{1F31F}', cardCount: 3),
  CategoryInfo(id: 'yesno', label: '예/아니오', emoji: '\u{2705}', cardCount: 1),
];
