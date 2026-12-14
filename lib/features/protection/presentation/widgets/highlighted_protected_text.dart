import 'package:flutter/material.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/entity_badge_chip.dart';

/// Renders protected text with color-coded inline placeholder pills
/// (e.g. `[RIB_1]`, `[PERSON_1]`, `[AMOUNT_MASKED]`) and automatic RTL/LTR.
class HighlightedProtectedText extends StatelessWidget {
  final String text;

  const HighlightedProtectedText({super.key, required this.text});

  static final RegExp _tokenRegex = RegExp(r'\[[A-Z0-9_]+\]');

  @override
  Widget build(BuildContext context) {
    final direction = TextDirectionHelper.resolve(text);
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in _tokenRegex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, match.start),
            style: const TextStyle(
              color: AppColors.slateInk,
              fontSize: 14.5,
              height: 1.65,
            ),
          ),
        );
      }

      final token = match.group(0)!;
      final isOverMasked = token.contains('MASKED');
      final baseType = token
          .replaceAll('[', '')
          .replaceAll(']', '')
          .split('_')
          .first;
      final color = isOverMasked
          ? AppColors.riskCrimson
          : EntityBadgeChip.colorForType(baseType);

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              token,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
      );

      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(cursor),
          style: const TextStyle(
            color: AppColors.slateInk,
            fontSize: 14.5,
            height: 1.65,
          ),
        ),
      );
    }

    return Directionality(
      textDirection: direction,
      child: SelectableText.rich(
        TextSpan(children: spans),
        textAlign: direction == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      ),
    );
  }
}
