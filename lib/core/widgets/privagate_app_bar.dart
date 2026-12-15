import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Shared Sovereign BankTech AppBar for PRIVAGATE.
///
/// Ergonomic mobile proportions aligned with the app's 16dp content grid and
/// 68dp CurvedBottomNavBar:
/// - Root tabs: navigation menu button (start) + centered crossfading title &
///   Live/Demo status dot + notification button (end)
/// - Sub-pages (`showBackButton: true`): back button (start) + concise title + optional trailing widget
class PrivagateAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onNotificationPressed;
  final bool hasUnreadNotifications;
  final bool showBackButton;
  final String? title;
  final bool? isLiveStatus;
  final DataSourceType? sourceType;
  final Widget? trailing;
  final double toolbarHeight;

  const PrivagateAppBar({
    super.key,
    this.onMenuPressed,
    this.onNotificationPressed,
    this.hasUnreadNotifications = true,
    this.showBackButton = false,
    this.title,
    this.isLiveStatus,
    this.sourceType,
    this.trailing,
    this.toolbarHeight = 72,
  });

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        height: toolbarHeight + topInset,
        padding: EdgeInsets.only(top: topInset),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.sovereignNavy,
              AppColors.sovereignNavyLight,
            ],
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.sovereignNavy.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Leading: Back button (sub-pages) or Navigation Menu button (root tabs)
              if (showBackButton)
                Tooltip(
                  message: MaterialLocalizations.of(context).backButtonTooltip,
                  child: _AppBarIconSurface(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).maybePop();
                    },
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                )
              else if (onMenuPressed != null)
                Tooltip(
                  message: 'Open navigation menu',
                  child: _AppBarIconSurface(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onMenuPressed!();
                    },
                    child: const _MenuBarsIcon(),
                  ),
                )
              else
                const SizedBox(width: 44, height: 44),

              // Center: Crossfading Screen Title + Live/Demo Status Dot on root tabs,
              // or left-aligned concise title on sub-pages.
              if (title != null && showBackButton) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ] else if (title != null)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: AnimatedSwitcher(
                      duration:
                          AppMotion.duration(context, AppMotion.appBarTitle),
                      switchInCurve: AppMotion.easeOutCubic,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0, 0.14),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: Row(
                        key: ValueKey('${title}_${isLiveStatus}_$sourceType'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (sourceType == DataSourceType.offline) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tokenSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 11,
                                    color: AppColors.sovereignNavy,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    context.tr('result.offlineEngine'),
                                    style: const TextStyle(
                                      color: AppColors.sovereignNavy,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 7),
                          ] else if (isLiveStatus != null) ...[
                            _LiveStatusDot(isLive: isLiveStatus!),
                            const SizedBox(width: 7),
                          ],
                          Flexible(
                            child: Text(
                              title!,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),

              // Trailing: Custom sub-page widget or Notification button
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ] else if (!showBackButton)
                Tooltip(
                  message: 'Notifications',
                  child: _AppBarIconSurface(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onNotificationPressed?.call();
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Center(
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        if (hasUnreadNotifications)
                          Positioned(
                            top: 9,
                            right: 10,
                            child: Container(
                              width: 8.5,
                              height: 8.5,
                              decoration: BoxDecoration(
                                color: AppColors.safeEmerald,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.sovereignNavy,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveStatusDot extends StatelessWidget {
  final bool isLive;

  const _LiveStatusDot({required this.isLive});

  @override
  Widget build(BuildContext context) {
    final color = isLive ? AppColors.safeEmerald : const Color(0xFF94A3B8);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.75, end: isLive ? 1.0 : 0.85),
      duration: AppMotion.duration(context, const Duration(milliseconds: 600)),
      builder: (context, scale, _) {
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: isLive
                  ? [
                      BoxShadow(
                        color: AppColors.safeEmerald.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      },
    );
  }
}

class _AppBarIconSurface extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _AppBarIconSurface({
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _MenuBarsIcon extends StatelessWidget {
  const _MenuBarsIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Container(
            width: 20,
            height: 2.2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 4.5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Container(
            width: 14,
            height: 2.2,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 4.5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Container(
            width: 17,
            height: 2.2,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}
