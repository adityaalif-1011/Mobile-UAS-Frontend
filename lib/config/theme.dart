import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF4338CA),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFEEF2FF),
          onPrimaryContainer: Color(0xFF312E81),
          secondary: Color(0xFF6B7280),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xFFF3F4F6),
          onSecondaryContainer: Color(0xFF374151),
          tertiary: Color(0xFF0284C7),
          onTertiary: Color(0xFFFFFFFF),
          tertiaryContainer: Color(0xFFF0F9FF),
          onTertiaryContainer: Color(0xFF075985),
          error: Color(0xFFDC2626),
          onError: Color(0xFFFFFFFF),
          errorContainer: Color(0xFFFEF2F2),
          onErrorContainer: Color(0xFF991B1B),
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF111827),
          surfaceContainerHighest: Color(0xFFF9FAFB),
          onSurfaceVariant: Color(0xFF6B7280),
          outline: Color(0xFFE5E7EB),
          outlineVariant: Color(0xFFF3F4F6),
          shadow: Color(0xFF000000),
          scrim: Color(0xFF000000),
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w300,
            letterSpacing: -0.02,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.01,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.02,
          ),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          margin: EdgeInsets.only(bottom: 8),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFFFFFFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFF4338CA), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFDC2626)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFDC2626), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          labelStyle: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          indicatorColor: const Color(0xFFEEF2FF),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          height: 64,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          elevation: 2,
          highlightElevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        dialogTheme: const DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        chipTheme: const ChipThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
        dividerTheme: const DividerThemeData(
          space: 0,
          thickness: 1,
          color: Color(0xFFE5E7EB),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF818CF8),
          onPrimary: Color(0xFF1E1B4B),
          primaryContainer: Color(0xFF312E81),
          onPrimaryContainer: Color(0xFFC7D2FE),
          secondary: Color(0xFF9CA3AF),
          onSecondary: Color(0xFF1F2937),
          secondaryContainer: Color(0xFF374151),
          onSecondaryContainer: Color(0xFFD1D5DB),
          tertiary: Color(0xFF38BDF8),
          onTertiary: Color(0xFF0C4A6E),
          error: Color(0xFFF87171),
          onError: Color(0xFF7F1D1D),
          errorContainer: Color(0xFF7F1D1D),
          onErrorContainer: Color(0xFFFECACA),
          surface: Color(0xFF1F2937),
          onSurface: Color(0xFFF9FAFB),
          surfaceContainerHighest: Color(0xFF111827),
          onSurfaceVariant: Color(0xFF9CA3AF),
          outline: Color(0xFF374151),
          outlineVariant: Color(0xFF1F2937),
          shadow: Color(0xFF000000),
          scrim: Color(0xFF000000),
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w300,
            letterSpacing: -0.02,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.01,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.02,
          ),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: Color(0xFF374151)),
          ),
          margin: EdgeInsets.only(bottom: 8),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF1F2937),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFF374151)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFF374151)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFF818CF8), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFF87171)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide(color: Color(0xFFF87171), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          labelStyle: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
          hintStyle: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          indicatorColor: const Color(0xFF312E81),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          height: 64,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          elevation: 2,
          highlightElevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        dialogTheme: const DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        chipTheme: const ChipThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
        dividerTheme: const DividerThemeData(
          space: 0,
          thickness: 1,
          color: Color(0xFF374151),
        ),
      );
}
