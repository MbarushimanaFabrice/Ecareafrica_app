import 'package:flutter/material.dart';

/// Education Care Africa brand colors extracted from the company logo.
class AppColors {
  AppColors._();

  // Primary palette — logo navy & blues
  static const Color primaryDark = Color(0xFF1A237E); // deep navy
  static const Color primary = Color(0xFF1565C0); // medium blue
  static const Color primaryLight = Color(0xFF2196F3); // bright blue
  static const Color primarySurface = Color(0xFFE3F2FD); // light blue tint

  // Accent — logo gold tassel
  static const Color accent = Color(0xFFF9A825);
  static const Color accentLight = Color(0xFFFFF8E1);

  // Semantic
  static const Color success = Color(0xFF388E3C); // logo green
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF0288D1);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF1A237E);
  static const Color textSecondary = Color(0xFF546E7A);
  static const Color textHint = Color(0xFF90A4AE);

  // Chat bubbles
  static const Color bubbleSent = Color(0xFF1565C0);
  static const Color bubbleReceived = Color(0xFFFFFFFF);
  static const Color bubbleBroadcast = Color(0xFFFFF8E1);

  // Online status
  static const Color online = Color(0xFF43A047);
  static const Color offline = Color(0xFF9E9E9E);

  // Soft card border used across module screens
  static const Color cardBorder = Color(0xFFE2E8F0);

  // ── Per-module accent colors (dashboard hub tiles & headers) ──
  static const Color modAttendance = Color(0xFF22C55E);
  static const Color modFees = Color(0xFFF59E0B);
  static const Color modPayments = Color(0xFF0EA5A4);
  static const Color modNotifications = Color(0xFF0288D1);
  static const Color modVisitors = Color(0xFF7C3AED);
  static const Color modBoarding = Color(0xFFEC4899);
  static const Color modReports = Color(0xFF1565C0);
  static const Color modTimetable = Color(0xFF6366F1);
  static const Color modChat = Color(0xFF14B8A6);
  static const Color modProfile = Color(0xFF3B82F6);
  static const Color modAssignments = Color(0xFFF97316);
  static const Color modResults = Color(0xFF8B5CF6);
}

/// Reusable gradients & shadows for the refreshed module UI.
class AppGradients {
  AppGradients._();

  /// Primary brand header gradient (navy → medium → bright blue).
  static const LinearGradient header = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF1976D2)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Builds a soft two-stop gradient from a single accent color.
  static LinearGradient accent(Color c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c, Color.lerp(c, AppColors.primaryDark, 0.35)!],
      );

  /// Ambient soft card shadow used by the module cards.
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];
}

/// App-wide Material theme built on Education Care Africa brand colors.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          background: AppColors.background,
          error: AppColors.error,
          onPrimary: AppColors.white,
          onSecondary: AppColors.primaryDark,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 2,
          shadowColor: AppColors.primary.withValues(alpha:0.12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: 28),
          headlineMedium: TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
              fontSize: 22),
          titleLarge: TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
              fontSize: 18),
          titleMedium: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 16),
          bodyLarge: TextStyle(color: AppColors.textPrimary, fontSize: 15),
          bodyMedium: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          bodySmall: TextStyle(color: AppColors.textHint, fontSize: 12),
        ),
        dividerTheme:
            const DividerThemeData(color: AppColors.divider, thickness: 1),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.primaryDark,
          elevation: 4,
        ),
      );
}
