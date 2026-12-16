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
    final c = context.privagateColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.sectionOverline.copyWith(color: c.mutedInk),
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

/// Enforces the 60% clean card surface rule: pure white fill (or dark navy in
/// dark mode), `1px` border, `16px` radius, subtle elevation, and optional tap.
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
    final c = context.privagateColors;
    final radius = BorderRadius.circular(AppSpacing.cardRadius);
    final decoration = BoxDecoration(
      color: backgroundColor ?? c.card,
      borderRadius: radius,
      border: Border.all(color: borderColor ?? c.hairlineBorder),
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

    return DecoratedBox(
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
    final c = context.privagateColors;
    final (bg, border, fg) = switch (tone) {
      PrivagateBannerTone.verified => (
          c.verifiedSoft,
          c.verified.withValues(alpha: 0.42),
          c.verified,
        ),
      PrivagateBannerTone.info => (
          c.accentSoft,
          c.hairlineBorder,
          c.primaryAction,
        ),
      PrivagateBannerTone.warning => (
          c.advisorySoft,
          c.advisory.withValues(alpha: 0.42),
          c.advisory,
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
              style: AppTypography.caption.copyWith(color: c.mutedInk),
            ),
          ],
        ],
      ),
    );
  }
}

/// Primary CTA aligned with web `.primary-button` (`#087F70` Security Teal).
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
    final c = context.privagateColors;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: c.primaryAction,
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
          : Icon(icon, size: 20, color: Colors.white),
      label: Text(label),
    );
  }
}

/// Enforces tabular hero KPI presentation with balanced spacing.
class PrivagateKpiTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const PrivagateKpiTile({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.heroKpi.copyWith(
              color: valueColor ?? c.primaryInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: c.mutedInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
