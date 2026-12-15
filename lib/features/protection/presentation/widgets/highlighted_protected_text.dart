import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Shared inline styling for protected tokens (`[PERSON_1]`, `[RIB_1]`, etc.).
///
/// Uses pure [TextSpan] styling (monochrome `#F1F5F9` highlight + `#0F172A`
/// bold monospace, or `#FEF2F2` / `#DC2626` for `*_MASKED` alerts) instead of
/// `WidgetSpan` boxes so line height stays uniform and mixed Arabic/French
/// punctuation never jumps.
class ProtectedTokenTextBuilder {
  ProtectedTokenTextBuilder._();

  static final RegExp tokenRegex = RegExp(r'\[[A-Z0-9_]+\]');

  static List<TextSpan> buildSpans({
    required String text,
    required PrivagateColors colors,
    required TextStyle baseStyle,
    bool isolateBidi = true,
  }) {
    final isRtl = TextDirectionHelper.resolve(text) == TextDirection.rtl;
    final spans = <TextSpan>[];
    var cursor = 0;

    for (final match in tokenRegex.allMatches(text)) {
      if (match.start > cursor) {
        final segment = text.substring(cursor, match.start);
        spans.add(
          TextSpan(
            text: (isolateBidi && isRtl)
                ? TextDirectionHelper.isolateMixedText(segment)
                : segment,
            style: baseStyle,
          ),
        );
      }

      final token = match.group(0)!;
      final isOverMasked = token.contains('MASKED');
      final bg = isOverMasked ? colors.dangerSoft : colors.tokenBackground;
      final fg = isOverMasked ? colors.danger : colors.tokenForeground;

      spans.add(
        TextSpan(
          text: (isolateBidi && isRtl)
              ? TextDirectionHelper.isolateLtr(token)
              : token,
          style: baseStyle.copyWith(
            color: fg,
            backgroundColor: bg,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
            fontFamilyFallback: const [
              'JetBrains Mono',
              'Roboto Mono',
              'monospace',
            ],
            letterSpacing: 0.1,
          ),
        ),
      );

      cursor = match.end;
    }

    if (cursor < text.length) {
      final tail = text.substring(cursor);
      spans.add(
        TextSpan(
          text: (isolateBidi && isRtl)
              ? TextDirectionHelper.isolateMixedText(tail)
              : tail,
          style: baseStyle,
        ),
      );
    }

    return spans;
  }
}

/// WhatsApp-style rich [TextEditingController] that highlights `[TOKEN]` spans
/// inline while typing with 1:1 character offsets for exact cursor/selection.
class ProtectedTextEditingController extends TextEditingController {
  ProtectedTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final colors = context.privagateColors;
    final baseStyle = (style ?? AppTypography.bodyDocument).copyWith(
      color: colors.primaryInk,
      height: 1.65,
    );

    // Must preserve exact character offsets in editable text (no extra BiDi
    // characters inserted) so selection & cursor math stay 100% accurate.
    return TextSpan(
      style: baseStyle,
      children: ProtectedTokenTextBuilder.buildSpans(
        text: text,
        colors: colors,
        baseStyle: baseStyle,
        isolateBidi: false,
      ),
    );
  }
}

/// Read-only protected text renderer using uniform inline [TextSpan]s and
/// Unicode BiDi LRI/PDI isolation (`\u2066...\u2069`) for mixed AR/FR text.
class HighlightedProtectedText extends StatelessWidget {
  final String text;

  const HighlightedProtectedText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.privagateColors;
    final direction = TextDirectionHelper.resolve(text);
    final baseStyle = TextStyle(
      color: colors.primaryInk,
      fontSize: 14.5,
      height: 1.65,
    );

    return Directionality(
      textDirection: direction,
      child: SelectableText.rich(
        TextSpan(
          style: baseStyle,
          children: ProtectedTokenTextBuilder.buildSpans(
            text: text,
            colors: colors,
            baseStyle: baseStyle,
            isolateBidi: true,
          ),
        ),
        textAlign:
            direction == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      ),
    );
  }
}
