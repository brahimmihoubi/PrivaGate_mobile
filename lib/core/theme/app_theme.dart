import 'package:flutter/material.dart';

/// PrivaGate Unified Design System (aligned 1:1 with `apps/web` & `packages/design-tokens`).
///
/// Light: Canvas `#EDF2F5`, Cards `#FFFFFF`, Soft Surface `#F7F9FA`, Border `#DDE5E9`,
/// Midnight Navy `#102235`, Security Teal `#087F70`, Accent Teal `#20B99A`.
/// Dark: Canvas `#0B1824`, Cards `#102235`, Soft Surface `#13283B`, Border `#294052`,
/// Ink `#EDF4F7`, Muted `#9FB0BC`.
class AppColors {
  AppColors._();

  /// Primary Brand & Dark Navy Anchor (`--navy`: `#102235`)
  static const Color sovereignNavy = Color(0xFF102235);

  /// Elevated Dark Surface Soft (`--surface-soft` dark: `#13283B`)
  static const Color sovereignNavyLight = Color(0xFF13283B);

  /// Dark Theme Canvas (`--bg` dark: `#0B1824`)
  static const Color darkCanvas = Color(0xFF0B1824);

  /// Dark Theme Border (`--border` dark: `#294052`)
  static const Color darkBorder = Color(0xFF294052);

  /// Dark Theme Text (`--text` dark: `#EDF4F7`)
  static const Color darkInk = Color(0xFFEDF4F7);

  /// Dark Theme Muted (`--muted` dark: `#9FB0BC`)
  static const Color darkMuted = Color(0xFF9FB0BC);

  /// Primary Security Accent (`--teal`: `#087F70`, web `.primary-button`)
  static const Color protectionCobalt = Color(0xFF087F70);

  /// Primary Security Accent Hover (`#066C60`)
  static const Color protectionCobaltHover = Color(0xFF066C60);

  /// Secondary Cyber / Mint Teal (`--teal-2`: `#20B99A`, focus ring & scan laser)
  static const Color accentTeal = Color(0xFF20B99A);

  /// Soft Teal Surface (`#E5F3F0`, web `.metric-teal` & `.dropzone-icon`)
  static const Color protectionCobaltSoft = Color(0xFFE5F3F0);

  /// Token / Neutral Surface (`#E8EEF3`, `packages/design-tokens` `surface`)
  static const Color tokenSurface = Color(0xFFE8EEF3);

  /// Functional Verified / Emerald (`#218557` / `#E7F5ED`, web `.metric-emerald`)
  static const Color safeEmerald = Color(0xFF218557);
  static const Color safeEmeraldSoft = Color(0xFFE7F5ED);

  /// Destructive / Blocked — Crimson (`#DC2626` / `#FEF2F2`)
  static const Color riskCrimson = Color(0xFFDC2626);
  static const Color riskCrimsonSoft = Color(0xFFFEF2F2);

  /// Review / Over-masking advisory (`#A46818` / `#FFF3DF`, web `.status-review`)
  static const Color warningAmber = Color(0xFFA46818);
  static const Color warningAmberSoft = Color(0xFFFFF3DF);

  /// Sensitive trace box highlight (`#F07B21`, web `.processing-trace-box`)
  static const Color traceOrange = Color(0xFFF07B21);

  /// Neutral Light Surfaces — `#EDF2F5` canvas, `#FFFFFF` cards, `#F7F9FA` soft, `#DDE5E9` border
  static const Color slateSurface = Color(0xFFEDF2F5);
  static const Color slateSoft = Color(0xFFF7F9FA);
  static const Color slateCard = Color(0xFFFFFFFF);
  static const Color slateBorder = Color(0xFFDDE5E9);
  static const Color slateMuted = Color(0xFF6F7D89);
  static const Color slateInk = Color(0xFF102235);
}

/// Strongly typed `ThemeExtension` carrying PrivaGate semantic color tokens.
@immutable
class PrivagateColors extends ThemeExtension<PrivagateColors> {
  final Color canvas;
  final Color card;
  final Color surfaceSoft;
  final Color hairlineBorder;
  final Color primaryInk;
  final Color mutedInk;
  final Color primaryAction;
  final Color accent;
  final Color accentSoft;
  final Color tokenBackground;
  final Color tokenForeground;
  final Color verified;
  final Color verifiedSoft;
  final Color danger;
  final Color dangerSoft;
  final Color advisory;
  final Color advisorySoft;
  final Color traceHighlight;

  const PrivagateColors({
    required this.canvas,
    required this.card,
    required this.surfaceSoft,
    required this.hairlineBorder,
    required this.primaryInk,
    required this.mutedInk,
    required this.primaryAction,
    required this.accent,
    required this.accentSoft,
    required this.tokenBackground,
    required this.tokenForeground,
    required this.verified,
    required this.verifiedSoft,
    required this.danger,
    required this.dangerSoft,
    required this.advisory,
    required this.advisorySoft,
    required this.traceHighlight,
  });

  static const PrivagateColors light = PrivagateColors(
    canvas: AppColors.slateSurface,
    card: AppColors.slateCard,
    surfaceSoft: AppColors.slateSoft,
    hairlineBorder: AppColors.slateBorder,
    primaryInk: AppColors.sovereignNavy,
    mutedInk: AppColors.slateMuted,
    primaryAction: AppColors.protectionCobalt,
    accent: AppColors.accentTeal,
    accentSoft: AppColors.protectionCobaltSoft,
    tokenBackground: AppColors.tokenSurface,
    tokenForeground: AppColors.slateInk,
    verified: AppColors.safeEmerald,
    verifiedSoft: AppColors.safeEmeraldSoft,
    danger: AppColors.riskCrimson,
    dangerSoft: AppColors.riskCrimsonSoft,
    advisory: AppColors.warningAmber,
    advisorySoft: AppColors.warningAmberSoft,
    traceHighlight: AppColors.traceOrange,
  );

  static const PrivagateColors dark = PrivagateColors(
    canvas: AppColors.darkCanvas,
    card: AppColors.sovereignNavy,
    surfaceSoft: AppColors.sovereignNavyLight,
    hairlineBorder: AppColors.darkBorder,
    primaryInk: AppColors.darkInk,
    mutedInk: AppColors.darkMuted,
    primaryAction: AppColors.protectionCobalt,
    accent: AppColors.accentTeal,
    accentSoft: Color(0xFF12363A),
    tokenBackground: AppColors.sovereignNavyLight,
    tokenForeground: AppColors.darkInk,
    verified: Color(0xFF58D5B9),
    verifiedSoft: Color(0xFF103534),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3A1A22),
    advisory: Color(0xFFFBBF24),
    advisorySoft: Color(0xFF352814),
    traceHighlight: AppColors.traceOrange,
  );

  @override
  PrivagateColors copyWith({
    Color? canvas,
    Color? card,
    Color? surfaceSoft,
    Color? hairlineBorder,
    Color? primaryInk,
    Color? mutedInk,
    Color? primaryAction,
    Color? accent,
    Color? accentSoft,
    Color? tokenBackground,
    Color? tokenForeground,
    Color? verified,
    Color? verifiedSoft,
    Color? danger,
    Color? dangerSoft,
    Color? advisory,
    Color? advisorySoft,
    Color? traceHighlight,
  }) {
    return PrivagateColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      hairlineBorder: hairlineBorder ?? this.hairlineBorder,
      primaryInk: primaryInk ?? this.primaryInk,
      mutedInk: mutedInk ?? this.mutedInk,
      primaryAction: primaryAction ?? this.primaryAction,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      tokenBackground: tokenBackground ?? this.tokenBackground,
      tokenForeground: tokenForeground ?? this.tokenForeground,
      verified: verified ?? this.verified,
      verifiedSoft: verifiedSoft ?? this.verifiedSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      advisory: advisory ?? this.advisory,
      advisorySoft: advisorySoft ?? this.advisorySoft,
      traceHighlight: traceHighlight ?? this.traceHighlight,
    );
  }

  @override
  PrivagateColors lerp(covariant PrivagateColors? other, double t) {
    if (other == null) return this;
    return PrivagateColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      hairlineBorder: Color.lerp(hairlineBorder, other.hairlineBorder, t)!,
      primaryInk: Color.lerp(primaryInk, other.primaryInk, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      tokenBackground: Color.lerp(tokenBackground, other.tokenBackground, t)!,
      tokenForeground: Color.lerp(tokenForeground, other.tokenForeground, t)!,
      verified: Color.lerp(verified, other.verified, t)!,
      verifiedSoft: Color.lerp(verifiedSoft, other.verifiedSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      advisory: Color.lerp(advisory, other.advisory, t)!,
      advisorySoft: Color.lerp(advisorySoft, other.advisorySoft, t)!,
      traceHighlight: Color.lerp(traceHighlight, other.traceHighlight, t)!,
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
      seedColor: AppColors.protectionCobalt,
      brightness: Brightness.light,
      primary: AppColors.protectionCobalt,
      secondary: AppColors.accentTeal,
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
            color: AppColors.accentTeal,
            width: 1.8,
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.protectionCobalt;
            }
            return AppColors.slateCard;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return AppColors.sovereignNavy;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: AppColors.slateBorder),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.slateCard,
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

  static ThemeData get darkTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.protectionCobalt,
      brightness: Brightness.dark,
      primary: AppColors.accentTeal,
      secondary: AppColors.protectionCobalt,
      error: const Color(0xFFF87171),
      surface: AppColors.darkCanvas,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      extensions: const [PrivagateColors.dark],
      fontFamilyFallback: const ['Noto Sans Arabic', 'Roboto', 'sans-serif'],
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.darkInk,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          color: AppColors.darkInk,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          color: AppColors.darkInk,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          color: AppColors.darkInk,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          color: AppColors.darkInk,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          color: AppColors.darkMuted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: AppColors.darkInk,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(
          color: AppColors.darkMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          color: AppColors.darkMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sovereignNavy,
        foregroundColor: AppColors.darkInk,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.darkInk,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.sovereignNavy,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.sovereignNavyLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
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
          borderSide: const BorderSide(
            color: AppColors.accentTeal,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF87171)),
        ),
        hintStyle: const TextStyle(color: AppColors.darkMuted, fontSize: 14),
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
          foregroundColor: AppColors.darkInk,
          side: const BorderSide(color: AppColors.darkBorder),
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.protectionCobalt;
            }
            return AppColors.sovereignNavyLight;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return AppColors.darkInk;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: AppColors.darkBorder),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.sovereignNavyLight,
        selectedColor: const Color(0xFF12363A),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: AppColors.darkInk,
        ),
      ),
    );
  }
}
