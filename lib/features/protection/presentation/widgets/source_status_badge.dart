import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Explicit UI Transparency Badge (SRS Section 3 — C4 Honesty Rule).
///
/// Displays `Live Engine` in emerald when the real Rust + Laravel stack
/// responded, or `Simulated Demo Data` in amber when the mock fallback served
/// the response.
class SourceStatusBadge extends StatelessWidget {
  final DataSourceType source;

  const SourceStatusBadge({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final isLive = source == DataSourceType.live;
    final fg = isLive ? AppColors.safeEmerald : AppColors.warningAmber;
    final bg = isLive ? AppColors.safeEmeraldSoft : AppColors.warningAmberSoft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              isLive
                  ? context.tr('result.liveEngine')
                  : context.tr('result.simulatedDemo'),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
