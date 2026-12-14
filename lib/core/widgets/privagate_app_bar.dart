import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Shared Sovereign BankTech AppBar for PRIVAGATE.
///
/// Uses strictly the original PRIVAGATE color palette
/// (`sovereignNavy`, `sovereignNavyLight`, `protectionCobalt`, `safeEmerald`)
/// and keeps the header minimalist with only:
/// - Navigation menu button (leading)
/// - PRIVAGATE emblem & wordmark (title)
/// - Notification icon button (trailing)
class PrivagateAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onNotificationPressed;
  final bool hasUnreadNotifications;
  final String? title;
  final double toolbarHeight;

  const PrivagateAppBar({
    super.key,
    this.onMenuPressed,
    this.onNotificationPressed,
    this.hasUnreadNotifications = true,
    this.title,
    this.toolbarHeight = 62,
  });

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final resolvedTitle = title ?? context.tr('app.name');

    return AppBar(
      toolbarHeight: toolbarHeight,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      elevation: 0,
      leadingWidth: 58,
      flexibleSpace: Container(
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
            bottom: Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.sovereignNavy.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      leading: onMenuPressed != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Center(
                child: Tooltip(
                  message: 'Open navigation menu',
                  child: _AppBarIconSurface(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onMenuPressed!();
                    },
                    child: const _MenuBarsIcon(),
                  ),
                ),
              ),
            )
          : null,
      titleSpacing: 10,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/icon/app_icon_rounded.png',
              width: 30,
              height: 30,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 30,
                height: 30,
                color: AppColors.sovereignNavyLight,
                child: const Icon(
                  Icons.shield_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              resolvedTitle,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: Center(
            child: Tooltip(
              message: 'Notifications',
              child: _AppBarIconSurface(
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (onNotificationPressed != null) {
                    onNotificationPressed!();
                  }
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    if (hasUnreadNotifications)
                      Positioned(
                        top: 8,
                        right: 9,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.safeEmerald,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.sovereignNavy,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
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
          width: 40,
          height: 40,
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
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            width: 18,
            height: 2.2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            width: 13,
            height: 2.2,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            width: 16,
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
