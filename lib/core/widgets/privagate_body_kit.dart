import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Shared UI/UX rule-enforcing body primitives for PRIVAGATE.
///
/// Guarantees consistent 60/30/10 visual hierarchy, 4pt/8pt spatial rhythm,
/// subtle elevation, haptic micro-feedback, and RTL/overflow safety across
/// Shield, Vault, Policy & Audit, and Settings tabs.

/// Enforces consistent overline section headings with optional trailing slot.
class PrivagateSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const PrivagateSectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.sectionOverline,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

/// Enforces the 60% clean card surface rule: pure white fill, `1px` Mist Slate
/// border, `16px` radius, subtle ambient Obsidian elevation, and optional tap.
class PrivagateSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  const PrivagateSurfaceCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.cardRadius);
    final decoration = BoxDecoration(
      color: backgroundColor ?? AppColors.slateCard,
      borderRadius: radius,
      border: Border.all(color: borderColor ?? AppColors.slateBorder),
      boxShadow: [
        BoxShadow(
          color: AppColors.sovereignNavy.withValues(alpha: 0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap!();
          },
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

enum PrivagateBannerTone { verified, info, warning }

/// Enforces semantic-only compliance & Zero-PII trust banners with overflow safety.
class PrivagateTrustBanner extends StatelessWidget {
  final PrivagateBannerTone tone;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool centered;

  const PrivagateTrustBanner({
    super.key,
    required this.tone,
    required this.icon,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      PrivagateBannerTone.verified => (
          AppColors.safeEmeraldSoft,
          AppColors.safeEmerald.withValues(alpha: 0.42),
          AppColors.safeEmerald,
        ),
      PrivagateBannerTone.info => (
          const Color(0xFFEDF2F7),
          AppColors.slateBorder,
          AppColors.sovereignNavy,
        ),
      PrivagateBannerTone.warning => (
          AppColors.warningAmberSoft,
          AppColors.warningAmber.withValues(alpha: 0.42),
          AppColors.warningAmber,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: subtitle == null ? 11 : 13,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment:
            centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                centered ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}

/// Enforces the single Thumb-Zone Primary CTA rule (`52px` Obsidian Ink + Cyber Teal icon).
class PrivagatePrimaryCta extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const PrivagatePrimaryCta({
    super.key,
    required this.label,
    required this.icon,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sovereignNavy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
      onPressed: isLoading
          ? null
          : () {
              if (onPressed != null) {
                HapticFeedback.lightImpact();
                onPressed!();
              }
            },
      icon: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : Icon(icon, size: 20, color: AppColors.protectionCobalt),
      label: Text(label),
    );
  }
}

/// Enforces tabular hero KPI presentation with balanced spacing.
class PrivagateKpiTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const PrivagateKpiTile({
    super.key,
    required this.value,
    required this.label,
    this.valueColor = AppColors.sovereignNavy,
  });

  @override
  Widget build(BuildContext context) {
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.heroKpi.copyWith(color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
