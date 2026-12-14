import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Unified PrivaGate brand logo badge backed by `assets/icon/app_icon_rounded.png`.
///
/// Used consistently across the Splash screen, Login screen, and Navigation Drawer
/// so the exact same split-gate shield emblem appears everywhere in the app.
class PrivagateLogoBadge extends StatelessWidget {
  final double size;
  final double? borderRadius;
  final bool showGlow;

  const PrivagateLogoBadge({
    super.key,
    this.size = 64,
    this.borderRadius,
    this.showGlow = false,
  });

  static const String assetPath = 'assets/icon/app_icon_rounded.png';

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.26);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: showGlow ? 0.16 : 0.12),
          width: showGlow ? 1.2 : 1.0,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.protectionCobalt.withValues(alpha: 0.24),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: AppColors.sovereignNavyLight,
            child: Icon(
              Icons.shield_rounded,
              color: Colors.white,
              size: size * 0.52,
            ),
          ),
        ),
      ),
    );
  }
}
