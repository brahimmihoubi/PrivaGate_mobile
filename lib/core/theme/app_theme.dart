import 'package:flutter/material.dart';

/// PrivaGate Midnight Obsidian & Cyber Teal Design System.
class AppColors {
  AppColors._();

  /// Primary Anchor — Obsidian Ink (`#09131F`)
  static const Color sovereignNavy = Color(0xFF09131F);
  /// Elevated Dark — Deep Slate Night (`#132236`)
  static const Color sovereignNavyLight = Color(0xFF132236);

  /// Signature Accent — Cyber Teal (`#0D9488`)
  static const Color protectionCobalt = Color(0xFF0D9488);
  /// Soft Accent Tint — Ice Teal Mist (`#F0FDFA`)
  static const Color protectionCobaltSoft = Color(0xFFF0FDFA);

  /// Semantic Verified — Signal Emerald (`#059669`)
  static const Color safeEmerald = Color(0xFF059669);
  static const Color safeEmeraldSoft = Color(0xFFECFDF5);

  /// Semantic Destructive — Muted Rose-Red (`#E11D48`)
  static const Color riskCrimson = Color(0xFFE11D48);
  static const Color riskCrimsonSoft = Color(0xFFFFF1F2);

  /// Semantic Warning — Warm Amber (`#D97706`)
  static const Color warningAmber = Color(0xFFD97706);
  static const Color warningAmberSoft = Color(0xFFFFFBEB);

  /// Neutral Surfaces — Cool Pearl & Mist Slate (`#F4F7FA` / `#DDE5EF`)
  static const Color slateSurface = Color(0xFFF4F7FA);
  static const Color slateCard = Color(0xFFFFFFFF);
  static const Color slateBorder = Color(0xFFDDE5EF);
  static const Color slateMuted = Color(0xFF5B6B7F);
  static const Color slateInk = Color(0xFF0F172A);
}

/// Centralized PRIVAGATE typography tokens (EN / FR / AR friendly).
class AppTypography {
  AppTypography._();

  static const TextStyle screenTitle = TextStyle(
    color: AppColors.sovereignNavy,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
  );

  static const TextStyle sectionOverline = TextStyle(
    color: AppColors.slateMuted,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.75,
  );

  static const TextStyle cardTitle = TextStyle(
    color: AppColors.sovereignNavy,
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle bodyDocument = TextStyle(
    color: AppColors.slateInk,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.slateMuted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  static const TextStyle heroKpi = TextStyle(
    color: AppColors.sovereignNavy,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle tabularMeta = TextStyle(
    color: AppColors.slateMuted,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoCode = TextStyle(
    color: AppColors.slateMuted,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

/// Strict 4pt / 8pt spatial rhythm & radius tokens for PRIVAGATE body layouts.
class AppSpacing {
  AppSpacing._();

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(16, 16, 16, 28);
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
  static const double sectionGap = 18;
  static const double cardGap = 12;
  static const double innerGap = 10;
  static const double cardRadius = 16;
  static const double controlRadius = 12;
  static const double pillRadius = 20;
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
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.sovereignNavy,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          color: AppColors.sovereignNavy,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          color: AppColors.sovereignNavy,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          color: AppColors.slateInk,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          color: AppColors.slateInk,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          color: AppColors.slateMuted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: AppColors.sovereignNavy,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(
          color: AppColors.slateMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          color: AppColors.slateMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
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
