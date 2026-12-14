import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Color-coded entity chip displaying entity type, count, and optional checksum badge.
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

  static Color colorForType(String type) {
    switch (type.toUpperCase()) {
      case 'RIB':
      case 'RIP':
      case 'CCP':
        return AppColors.protectionCobalt;
      case 'NIF':
      case 'NIN':
      case 'CARD':
        return AppColors.sovereignNavyLight;
      case 'PHONE_DZ':
      case 'EMAIL':
      case 'DOB':
        return AppColors.safeEmerald;
      case 'PERSON':
      case 'ADDRESS':
      case 'ORG':
        return AppColors.sovereignNavy;
      default:
        return AppColors.warningAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorForType(entityType);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entityType,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (checksumVerified) ...[
            const SizedBox(width: 5),
            const Tooltip(
              message: 'Checksum verified (Mod-97 / Luhn)',
              child: Icon(
                Icons.verified_rounded,
                size: 14,
                color: AppColors.safeEmerald,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
