import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Data model for a single destination in [CurvedBottomNavBar].
class CurvedNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const CurvedNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Shared, reusable Curved-Notch Floating-Circle Bottom Navigation Bar.
///
/// Styled after the reference curved-notch animation:
/// - Full-width crisp white bar with a smoothly sliding semicircular concave
///   cradle and rounded shoulder fillets beneath the active tab.
/// - Floating crisp white circular emblem seated inside the concave cutout
///   with a subtle elevation shadow & active Sovereign Navy (`#0B1F3A`) icon.
/// - Clipped rise-from-bottom spring icon animation (`Curves.easeOutBack`) on
///   tab transitions, SafeArea bottom inset handling, and subtle haptics.
class CurvedBottomNavBar extends StatefulWidget {
  final List<CurvedNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color barColor;
  final Color circleColor;
  final Color activeIconColor;
  final Color inactiveColor;
  final Color activeLabelColor;
  final Color notchRimColor;
  final double barHeight;
  final Duration animationDuration;

  const CurvedBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.barColor = Colors.white,
    this.circleColor = Colors.white,
    this.activeIconColor = AppColors.sovereignNavy,
    this.inactiveColor = AppColors.slateMuted,
    this.activeLabelColor = AppColors.sovereignNavy,
    this.notchRimColor = AppColors.sovereignNavy,
    this.barHeight = 68,
    this.animationDuration = const Duration(milliseconds: 380),
  }) : assert(items.length >= 2, 'CurvedBottomNavBar requires at least 2 items.');

  /// Canonical 4-tab PRIVAGATE navigation items matching the mobile views:
  /// 1. Shield   (`ShieldInputPage` [Text | File | Scan] -> `ShieldResultPage` -> `DiffInspectorPage`)
  /// 2. Vault    (`VaultSessionPage` — Ephemeral Vault TTL, Rehydrate & Purge)
  /// 3. Policy   (`EvaluationLabPage` [Policy & Audit] -> `AuditLogProofPage`)
  /// 4. Settings (`GovControlPage` — Gateway Controls & Runtime Connectivity)
  static const List<CurvedNavItem> privagateItems = [
    CurvedNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    CurvedNavItem(
      icon: Icons.shield_outlined,
      activeIcon: Icons.shield_rounded,
      label: 'Shield',
    ),
    CurvedNavItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Vault',
    ),
    CurvedNavItem(
      icon: Icons.verified_user_outlined,
      activeIcon: Icons.verified_user_rounded,
      label: 'Policy',
    ),
    CurvedNavItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  /// Shared factory pre-configured with PRIVAGATE's 4 main tabs and styling.
  factory CurvedBottomNavBar.privagate({
    Key? key,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return CurvedBottomNavBar(
      key: key,
      items: privagateItems,
      currentIndex: currentIndex,
      onTap: onTap,
    );
  }

  @override
  State<CurvedBottomNavBar> createState() => _CurvedBottomNavBarState();
}

class _CurvedBottomNavBarState extends State<CurvedBottomNavBar>
    with TickerProviderStateMixin {
  late final AnimationController _slideController;
  late final AnimationController _iconPopController;

  late Animation<double> _positionAnim;
  late Animation<double> _iconRiseAnim;

  double _currentPos = 0;

  @override
  void initState() {
    super.initState();
    _currentPos = widget.currentIndex.toDouble();

    _slideController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _iconPopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..value = 1.0;

    _positionAnim = AlwaysStoppedAnimation<double>(_currentPos);
    _iconRiseAnim = CurvedAnimation(
      parent: _iconPopController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _slideController.duration =
        AppMotion.duration(context, widget.animationDuration);
    _iconPopController.duration =
        AppMotion.duration(context, const Duration(milliseconds: 320));
  }

  @override
  void didUpdateWidget(covariant CurvedBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final start = _positionAnim.value;
      final end = widget.currentIndex.toDouble();

      _positionAnim = Tween<double>(begin: start, end: end).animate(
        CurvedAnimation(
          parent: _slideController,
          curve: Curves.easeOutCubic,
        ),
      );

      _slideController
        ..reset()
        ..forward();

      _iconPopController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _iconPopController.dispose();
    super.dispose();
  }

  /// Tab targets & labels depend only on [currentIndex], so they are built
  /// once per widget update and passed as the AnimatedBuilder `child` instead
  /// of being rebuilt on every animation frame.
  Widget _buildTabRow(int itemCount) {
    return Row(
      children: List.generate(itemCount, (index) {
        final item = widget.items[index];
        final isSelected = index == widget.currentIndex;

        return Expanded(
          child: Semantics(
            selected: isSelected,
            button: true,
            label: item.label,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap(index);
              },
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: isSelected ? 0.0 : 1.0,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 180),
                      scale: isSelected ? 0.6 : 1.0,
                      child: Icon(
                        item.icon,
                        size: 23,
                        color: widget.inactiveColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        duration:
                            const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? widget.activeLabelColor
                              : widget.inactiveColor,
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const double circleDiameter = 54;
    const double circleProtrusion = 20;
    final double totalBarHeight = widget.barHeight + bottomInset;
    final double totalWidgetHeight = totalBarHeight + circleProtrusion;
    final itemCount = widget.items.length;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    // Isolates the per-frame notch repaint from the page content above.
    return RepaintBoundary(
      child: SizedBox(
        height: totalWidgetHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final itemWidth = width / itemCount;

            return AnimatedBuilder(
              animation:
                  Listenable.merge([_slideController, _iconPopController]),
              child: _buildTabRow(itemCount),
              builder: (context, tabRow) {
                final animatedIndex = _positionAnim.value;
                final notchCenterX = isRtl
                    ? width - ((animatedIndex + 0.5) * itemWidth)
                    : (animatedIndex + 0.5) * itemWidth;
                final riseT = _iconRiseAnim.value;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Curved Notched Bar Surface
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: totalBarHeight,
                      child: CustomPaint(
                        painter: _CurvedNotchBarPainter(
                          notchCenterX: notchCenterX,
                          notchRadius: (circleDiameter / 2) + 7,
                          barColor: widget.barColor,
                          borderColor: context.privagateColors.hairlineBorder,
                          notchRimColor: widget.notchRimColor,
                        ),
                      ),
                    ),

                    // 2. Floating Crisp White Circular Emblem inside the Concave Notch
                    Positioned(
                      left: notchCenterX - (circleDiameter / 2),
                      top: 0,
                      width: circleDiameter,
                      height: circleDiameter,
                      child: IgnorePointer(
                        child: Transform.scale(
                          scale: 1.0 +
                              (math.sin(_slideController.value * math.pi) *
                                  0.08),
                          child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: widget.circleColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  widget.notchRimColor.withValues(alpha: 0.14),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.notchRimColor
                                    .withValues(alpha: 0.22),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(0, (1.0 - riseT) * 26),
                                // Fade via icon color alpha instead of an
                                // Opacity widget (avoids a saveLayer per frame).
                                child: Icon(
                                  widget.items[widget.currentIndex].activeIcon,
                                  color: widget.activeIconColor.withValues(
                                    alpha: riseT.clamp(0.0, 1.0),
                                  ),
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        ),
                      ),
                    ),

                    // 3. Interactive Tab Targets & Labels (built once, reused)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: bottomInset,
                      height: widget.barHeight,
                      child: tabRow!,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Paints the full-width bottom bar with a smooth semicircular concave cradle
/// and rounded shoulder fillets.
class _CurvedNotchBarPainter extends CustomPainter {
  final double notchCenterX;
  final double notchRadius;
  final Color barColor;
  final Color borderColor;
  final Color notchRimColor;

  _CurvedNotchBarPainter({
    required this.notchCenterX,
    required this.notchRadius,
    required this.barColor,
    required this.borderColor,
    required this.notchRimColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildNotchPath(size);

    // Subtle elevation shadow above the bar
    canvas.drawShadow(
      path,
      notchRimColor.withValues(alpha: 0.14),
      10,
      false,
    );

    final fillPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Crisp hairline contour along the bar + notch
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(path, borderPaint);
  }

  Path _buildNotchPath(Size size) {
    const double shoulderRadius = 12.0;
    final double r = notchRadius;
    final double cx = notchCenterX.clamp(
      r + shoulderRadius + 4,
      math.max(r + shoulderRadius + 4, size.width - r - shoulderRadius - 4),
    );

    final double notchDepth = r * 0.92;
    final double leftEdge = cx - r - shoulderRadius;
    final double rightEdge = cx + r + shoulderRadius;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(math.max(0, leftEdge), 0)
      ..cubicTo(
        cx - r - (shoulderRadius * 0.25),
        0,
        cx - r,
        notchDepth * 0.22,
        cx - r * 0.92,
        notchDepth * 0.54,
      )
      ..cubicTo(
        cx - r * 0.78,
        notchDepth * 1.08,
        cx + r * 0.78,
        notchDepth * 1.08,
        cx + r * 0.92,
        notchDepth * 0.54,
      )
      ..cubicTo(
        cx + r,
        notchDepth * 0.22,
        cx + r + (shoulderRadius * 0.25),
        0,
        math.min(size.width, rightEdge),
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _CurvedNotchBarPainter oldDelegate) {
    return oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.barColor != barColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.notchRimColor != notchRimColor;
  }
}
