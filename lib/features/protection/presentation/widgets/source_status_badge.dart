import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Compact Origin Status Pill (`Live` in Emerald, `Offline` in Obsidian/Slate,
/// or `Demo` in muted slate).
class SourceStatusBadge extends StatelessWidget {
  final DataSourceType source;
  final bool compact;

  const SourceStatusBadge({
    super.key,
    required this.source,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final (fg, bg, border, label) = switch (source) {
      DataSourceType.live => (
          c.verified,
          c.verifiedSoft,
          c.verified.withValues(alpha: 0.35),
          context.tr('result.liveEngine'),
        ),
      DataSourceType.offline => (
          c.primaryInk,
          c.tokenBackground,
          c.hairlineBorder,
          context.tr('result.offlineEngine'),
        ),
      DataSourceType.mockFallback => (
          c.mutedInk,
          c.tokenBackground,
          c.hairlineBorder,
          context.tr('result.simulatedDemo'),
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (source == DataSourceType.offline)
            Icon(Icons.lock_outline_rounded, size: 11, color: fg)
          else
            Container(
              width: 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                color: fg,
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
