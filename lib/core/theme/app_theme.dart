import 'package:flutter/material.dart';

/// HimayaGate Sovereign Banking Design System (SRS Section 9).
class AppColors {
  AppColors._();

  /// Primary Sovereign Navy (`#0B1F3A`)
  static const Color sovereignNavy = Color(0xFF0B1F3A);
  static const Color sovereignNavyLight = Color(0xFF143159);

  /// Protection Cobalt (`#2563EB`)
  static const Color protectionCobalt = Color(0xFF2563EB);
  static const Color protectionCobaltSoft = Color(0xFFEFF6FF);

  /// Safe Emerald (`#10B981`)
  static const Color safeEmerald = Color(0xFF10B981);
  static const Color safeEmeraldSoft = Color(0xFFECFDF5);

  /// Risk Crimson (`#EF4444`)
  static const Color riskCrimson = Color(0xFFEF4444);
  static const Color riskCrimsonSoft = Color(0xFFFEF2F2);

  /// Warning Amber (Simulated Demo / Over-Mask warnings)
  static const Color warningAmber = Color(0xFFD97706);
  static const Color warningAmberSoft = Color(0xFFFFFBEB);

  /// Crisp Light Slate Surfaces (`#F8FAFC`)
  static const Color slateSurface = Color(0xFFF8FAFC);
  static const Color slateCard = Color(0xFFFFFFFF);
  static const Color slateBorder = Color(0xFFE2E8F0);
  static const Color slateMuted = Color(0xFF64748B);
  static const Color slateInk = Color(0xFF0F172A);
}

/// Detects whether a UTF-8 string should render Right-to-Left (Arabic)
/// or Left-to-Right (French / English).
class TextDirectionHelper {
  TextDirectionHelper._();

  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');

  static bool containsArabic(String text) => _arabicRegex.hasMatch(text);

  static TextDirection resolve(String text) {
    if (text.trim().isEmpty) return TextDirection.ltr;
    final arabicMatches = _arabicRegex.allMatches(text).length;
    final latinMatches = RegExp(r'[A-Za-z]').allMatches(text).length;
    return arabicMatches >= latinMatches && arabicMatches > 0
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.protectionCobalt,
      brightness: Brightness.light,
      primary: AppColors.protectionCobalt,
      secondary: AppColors.safeEmerald,
      error: AppColors.riskCrimson,
      surface: AppColors.slateSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: AppColors.slateSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sovereignNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.slateCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.slateBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.protectionCobalt,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.riskCrimson),
        ),
        hintStyle: const TextStyle(color: AppColors.slateMuted, fontSize: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.protectionCobalt,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.sovereignNavy,
          side: const BorderSide(color: AppColors.slateBorder),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.protectionCobaltSoft,
        side: const BorderSide(color: AppColors.slateBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: AppColors.slateInk,
        ),
      ),
    );
  }
}
