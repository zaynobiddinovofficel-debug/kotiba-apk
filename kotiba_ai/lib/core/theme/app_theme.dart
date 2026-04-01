import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.warmPrimary,
          brightness: Brightness.light,
          background: AppColors.warmBg,
          surface: AppColors.warmCard,
          primary: AppColors.warmPrimary,
          onPrimary: Colors.white,
          onBackground: AppColors.warmText,
          onSurface: AppColors.warmText,
        ),
        scaffoldBackgroundColor: AppColors.warmBg,
        cardColor: AppColors.warmCard,
        dividerColor: AppColors.warmBorder,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.warmBg,
          foregroundColor: AppColors.warmText,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.warmText,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.warmPrimary,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warmPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.warmPrimary,
            side: const BorderSide(color: AppColors.warmPrimary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.warmCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.warmBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.warmBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.warmPrimary, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.warmMuted),
          hintStyle: const TextStyle(color: AppColors.warmMuted),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.warmPrimaryLight,
          labelStyle: const TextStyle(color: AppColors.warmPrimaryDark),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w700),
          displayMedium: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w700),
          headlineLarge: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w500),
          titleSmall: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: AppColors.warmText),
          bodyMedium: TextStyle(color: AppColors.warmText),
          bodySmall: TextStyle(color: AppColors.warmMuted),
          labelLarge: TextStyle(color: AppColors.warmText, fontWeight: FontWeight.w500),
          labelMedium: TextStyle(color: AppColors.warmMuted),
          labelSmall: TextStyle(color: AppColors.warmMuted),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.warmPrimary,
          brightness: Brightness.dark,
          background: AppColors.darkBg,
          surface: AppColors.darkCard,
          primary: AppColors.warmPrimary,
          onPrimary: Colors.white,
          onBackground: AppColors.darkText,
          onSurface: AppColors.darkText,
        ),
        scaffoldBackgroundColor: AppColors.darkBg,
        cardColor: AppColors.darkCard,
        dividerColor: AppColors.darkBorder,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBg,
          foregroundColor: AppColors.darkText,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.warmPrimary,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warmPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.warmPrimary,
            side: const BorderSide(color: AppColors.warmPrimary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.warmPrimary, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.darkMuted),
          hintStyle: const TextStyle(color: AppColors.darkMuted),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700),
          displayMedium: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700),
          headlineLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w500),
          titleSmall: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: AppColors.darkText),
          bodyMedium: TextStyle(color: AppColors.darkText),
          bodySmall: TextStyle(color: AppColors.darkMuted),
          labelLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w500),
          labelMedium: TextStyle(color: AppColors.darkMuted),
          labelSmall: TextStyle(color: AppColors.darkMuted),
        ),
      );
}
