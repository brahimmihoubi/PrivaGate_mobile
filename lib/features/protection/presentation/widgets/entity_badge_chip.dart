import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Monochrome entity chip displaying entity type, count, and optional checksum badge.
///
/// Uses `#F1F5F9` fill + `#0F172A` monospace text with `1px` `#E5E7EB` border
/// (`softWrap: false` prevents multi-line breaks on `PHONE_DZ` or `EMAIL`).
class EntityBadgeChip extends StatelessWidget {
  final String entityType;
  final int count;
  final bool checksumVerified;

  const EntityBadgeChip({
    super.key,
    required this.entityType,
    required this.count,
    this.checksumVerified = false,
  });

  /// Kept for backward compatibility; all standard entity tokens now share the
  /// unified monochrome Obsidian/Slate palette with zero rainbow badges.
  static Color colorForType(String type) => AppColors.sovereignNavy;

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.tokenBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.hairlineBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entityType,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: c.tokenForeground,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
              fontFamilyFallback: const [
                'JetBrains Mono',
                'Roboto Mono',
                'monospace',
              ],
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: c.primaryInk,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (checksumVerified) ...[
            const SizedBox(width: 5),
            Tooltip(
              message: 'Checksum verified (Mod-97 / Luhn)',
              child: Icon(
                Icons.verified_rounded,
                size: 14,
                color: c.verified,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
