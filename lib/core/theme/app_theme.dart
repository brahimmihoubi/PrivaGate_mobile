import 'package:flutter/material.dart';

/// PrivaGate Unified Minimalist Design System (aligned with `apps/web`).
///
/// Monochrome Obsidian (`#0F172A`) & crisp neutral surfaces (`#F8F9FA` / `#FFFFFF`
/// / `#E5E7EB`) with Emerald (`#059669`) reserved strictly for Verified / Live
/// states and Crimson (`#DC2626`) reserved strictly for Purge / Blocked alerts.
class AppColors {
  AppColors._();

  /// Primary Brand & Ink — Deep Obsidian (`#0F172A`)
  static const Color sovereignNavy = Color(0xFF0F172A);

  /// Elevated Dark Slate (`#1E293B`)
  static const Color sovereignNavyLight = Color(0xFF1E293B);

  /// Primary Accent (unified monochrome Obsidian `#0F172A` per upgrade report)
  static const Color protectionCobalt = Color(0xFF0F172A);

  /// Soft Neutral Accent Surface (`#F1F5F9`)
  static const Color protectionCobaltSoft = Color(0xFFF1F5F9);

  /// Monochrome Token Pill Surface (`#F1F5F9`)
  static const Color tokenSurface = Color(0xFFF1F5F9);

  /// Single Functional Status — Muted Emerald (`#059669` / `#ECFDF5`)
  static const Color safeEmerald = Color(0xFF059669);
  static const Color safeEmeraldSoft = Color(0xFFECFDF5);

  /// Destructive / Blocked — Crimson (`#DC2626` / `#FEF2F2`)
  static const Color riskCrimson = Color(0xFFDC2626);
  static const Color riskCrimsonSoft = Color(0xFFFEF2F2);

  /// Subtle Neutral-Amber for Demo / Over-masking advisory (`#B45309` / `#FFFBEB`)
  static const Color warningAmber = Color(0xFFB45309);
  static const Color warningAmberSoft = Color(0xFFFFFBEB);

  /// Neutral Surfaces — `#F8F9FA` canvas, `#FFFFFF` cards, `#E5E7EB` hairline
  static const Color slateSurface = Color(0xFFF8F9FA);
  static const Color slateCard = Color(0xFFFFFFFF);
  static const Color slateBorder = Color(0xFFE5E7EB);
  static const Color slateMuted = Color(0xFF6B7280);
  static const Color slateInk = Color(0xFF0F172A);
}

/// Strongly typed `ThemeExtension` carrying PrivaGate semantic color tokens.
@immutable
class PrivagateColors extends ThemeExtension<PrivagateColors> {
  final Color canvas;
  final Color card;
  final Color hairlineBorder;
  final Color primaryInk;
  final Color mutedInk;
  final Color tokenBackground;
  final Color tokenForeground;
  final Color verified;
  final Color verifiedSoft;
  final Color danger;
  final Color dangerSoft;
  final Color advisory;
  final Color advisorySoft;

  const PrivagateColors({
    required this.canvas,
    required this.card,
    required this.hairlineBorder,
    required this.primaryInk,
    required this.mutedInk,
    required this.tokenBackground,
    required this.tokenForeground,
    required this.verified,
    required this.verifiedSoft,
    required this.danger,
    required this.dangerSoft,
    required this.advisory,
    required this.advisorySoft,
  });

  static const PrivagateColors light = PrivagateColors(
    canvas: AppColors.slateSurface,
    card: AppColors.slateCard,
    hairlineBorder: AppColors.slateBorder,
    primaryInk: AppColors.sovereignNavy,
    mutedInk: AppColors.slateMuted,
    tokenBackground: AppColors.tokenSurface,
    tokenForeground: AppColors.slateInk,
    verified: AppColors.safeEmerald,
    verifiedSoft: AppColors.safeEmeraldSoft,
    danger: AppColors.riskCrimson,
    dangerSoft: AppColors.riskCrimsonSoft,
    advisory: AppColors.warningAmber,
    advisorySoft: AppColors.warningAmberSoft,
  );

  @override
  PrivagateColors copyWith({
    Color? canvas,
    Color? card,
    Color? hairlineBorder,
    Color? primaryInk,
    Color? mutedInk,
    Color? tokenBackground,
    Color? tokenForeground,
    Color? verified,
    Color? verifiedSoft,
    Color? danger,
    Color? dangerSoft,
    Color? advisory,
    Color? advisorySoft,
  }) {
    return PrivagateColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      hairlineBorder: hairlineBorder ?? this.hairlineBorder,
      primaryInk: primaryInk ?? this.primaryInk,
      mutedInk: mutedInk ?? this.mutedInk,
      tokenBackground: tokenBackground ?? this.tokenBackground,
      tokenForeground: tokenForeground ?? this.tokenForeground,
      verified: verified ?? this.verified,
      verifiedSoft: verifiedSoft ?? this.verifiedSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      advisory: advisory ?? this.advisory,
      advisorySoft: advisorySoft ?? this.advisorySoft,
    );
  }

  @override
  PrivagateColors lerp(covariant PrivagateColors? other, double t) {
    if (other == null) return this;
    return PrivagateColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      hairlineBorder: Color.lerp(hairlineBorder, other.hairlineBorder, t)!,
      primaryInk: Color.lerp(primaryInk, other.primaryInk, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      tokenBackground: Color.lerp(tokenBackground, other.tokenBackground, t)!,
      tokenForeground: Color.lerp(tokenForeground, other.tokenForeground, t)!,
      verified: Color.lerp(verified, other.verified, t)!,
      verifiedSoft: Color.lerp(verifiedSoft, other.verifiedSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      advisory: Color.lerp(advisory, other.advisory, t)!,
      advisorySoft: Color.lerp(advisorySoft, other.advisorySoft, t)!,
    );
  }
}

extension PrivagateThemeContext on BuildContext {
  PrivagateColors get privagateColors =>
      Theme.of(this).extension<PrivagateColors>() ?? PrivagateColors.light;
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
    color: AppColors.slateInk,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontFamily: 'monospace',
    fontFamilyFallback: ['JetBrains Mono', 'Roboto Mono', 'monospace'],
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

/// Detects text direction and isolates embedded LTR tokens (RIB, placeholders,
/// amounts, dates) inside mixed Arabic / French sentences using Unicode LRI/PDI
/// markers (`\u2066...\u2069`) so brackets and colons never flip in RTL runs.
class TextDirectionHelper {
  TextDirectionHelper._();

  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');
  static final RegExp _latinRegex = RegExp(r'[A-Za-z]');
  static final RegExp _ltrSegmentRegex = RegExp(
    r'(\[[A-Z0-9_]+\]|[A-Za-z0-9][A-Za-z0-9\.\-:/,_ ]*[A-Za-z0-9])',
  );

  /// Unicode Left-to-Right Isolate (`LRI`) and Pop Directional Isolate (`PDI`).
  static const String lri = '\u2066';
  static const String pdi = '\u2069';

  static bool containsArabic(String text) => _arabicRegex.hasMatch(text);

  /// Wraps [token] in Unicode LRI/PDI markers so its brackets & numbers render
  /// strictly left-to-right even inside RTL Arabic paragraphs.
  static String isolateLtr(String token) => '$lri$token$pdi';

  /// Isolates embedded LTR segments (RIBs, dates, amounts, ASCII codes) when
  /// [text] contains Arabic characters.
  static String isolateMixedText(String text) {
    if (!containsArabic(text)) return text;
    return text.replaceAllMapped(
      _ltrSegmentRegex,
      (m) => isolateLtr(m.group(0)!),
    );
  }

  static TextDirection resolve(String text) {
    if (text.trim().isEmpty) return TextDirection.ltr;
    final arabicMatches = _arabicRegex.allMatches(text).length;
    final latinMatches = _latinRegex.allMatches(text).length;
    return arabicMatches >= latinMatches && arabicMatches > 0
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.sovereignNavy,
      brightness: Brightness.light,
      primary: AppColors.sovereignNavy,
      secondary: AppColors.safeEmerald,
      error: AppColors.riskCrimson,
      surface: AppColors.slateSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: AppColors.slateSurface,
      extensions: const [PrivagateColors.light],
      fontFamilyFallback: const ['Noto Sans Arabic', 'Roboto', 'sans-serif'],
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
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
            color: AppColors.sovereignNavy,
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
          backgroundColor: AppColors.sovereignNavy,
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
        selectedColor: AppColors.tokenSurface,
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
