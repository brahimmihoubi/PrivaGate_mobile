import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';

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
/// Features:
/// - Smoothly sliding concave circular notch (`CustomPainter`) under the active tab.
/// - Floating circular emblem seated inside the notch with a uniform cutout gap.
/// - Rising spring-pop icon transition (`ClipOval` + slide-up + scale) when switching tabs.
/// - SafeArea bottom padding & subtle haptic feedback.
class CurvedBottomNavBar extends StatefulWidget {
  final List<CurvedNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color barColor;
  final Color circleColor;
  final Color activeIconColor;
  final Color inactiveColor;
  final Color activeLabelColor;
  final double barHeight;
  final Duration animationDuration;

  const CurvedBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.barColor = Colors.white,
    this.circleColor = AppColors.sovereignNavy,
    this.activeIconColor = Colors.white,
    this.inactiveColor = AppColors.slateMuted,
    this.activeLabelColor = AppColors.sovereignNavy,
    this.barHeight = 68,
    this.animationDuration = const Duration(milliseconds: 380),
  }) : assert(items.length >= 2, 'CurvedBottomNavBar requires at least 2 items.');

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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    const double circleDiameter = 54;
    const double circleProtrusion = 20;
    final double totalBarHeight = widget.barHeight + bottomInset;
    final double totalWidgetHeight = totalBarHeight + circleProtrusion;

    return SizedBox(
      height: totalWidgetHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final itemCount = widget.items.length;
          final itemWidth = width / itemCount;

          return AnimatedBuilder(
            animation: Listenable.merge([_slideController, _iconPopController]),
            builder: (context, _) {
              final animatedIndex = _positionAnim.value;
              final notchCenterX = (animatedIndex + 0.5) * itemWidth;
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
                        borderColor: AppColors.slateBorder,
                      ),
                    ),
                  ),

                  // 2. Floating Circular Emblem inside the Concave Notch
                  Positioned(
                    left: notchCenterX - (circleDiameter / 2),
                    top: 0,
                    width: circleDiameter,
                    height: circleDiameter,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.circleColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: widget.circleColor.withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Center(
                            child: Transform.translate(
                              // Iconic rise-from-bottom animation (frames 0:05 -> 0:06)
                              offset: Offset(0, (1.0 - riseT) * 26),
                              child: Opacity(
                                opacity: riseT.clamp(0.0, 1.0),
                                child: Icon(
                                  widget.items[widget.currentIndex].activeIcon,
                                  color: widget.activeIconColor,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Interactive Tab Targets & Labels
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: bottomInset,
                    height: widget.barHeight,
                    child: Row(
                      children: List.generate(itemCount, (index) {
                        final item = widget.items[index];
                        final isSelected = index == widget.currentIndex;

                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              if (!isSelected) {
                                HapticFeedback.selectionClick();
                                widget.onTap(index);
                              }
                            },
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                // Inactive icon fades & drops out smoothly when active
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
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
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
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Paints the full-width bottom bar with a smooth semicircular concave cradle
/// and rounded shoulder fillets centered at [notchCenterX].
class _CurvedNotchBarPainter extends CustomPainter {
  final double notchCenterX;
  final double notchRadius;
  final Color barColor;
  final Color borderColor;

  _CurvedNotchBarPainter({
    required this.notchCenterX,
    required this.notchRadius,
    required this.barColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildNotchPath(size);

    // Subtle elevation shadow above the bar
    canvas.drawShadow(
      path,
      AppColors.sovereignNavy.withValues(alpha: 0.14),
      10,
      false,
    );

    final fillPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Crisp hairline top edge along the bar + notch contour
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

    // Geometry: smooth tangent join between top edge (y=0),
    // convex shoulder fillet (radius = shoulderRadius), and concave notch arc (radius = r).
    final double notchDepth = r * 0.88;
    final double leftEdge = cx - r - shoulderRadius;
    final double rightEdge = cx + r + shoulderRadius;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(math.max(0, leftEdge), 0)
      // Left rounded shoulder into the concave cradle
      ..cubicTo(
        cx - r - (shoulderRadius * 0.25),
        0,
        cx - r,
        notchDepth * 0.22,
        cx - r * 0.92,
        notchDepth * 0.52,
      )
      // Semicircular concave cradle beneath the floating circle
      ..cubicTo(
        cx - r * 0.78,
        notchDepth * 1.05,
        cx + r * 0.78,
        notchDepth * 1.05,
        cx + r * 0.92,
        notchDepth * 0.52,
      )
      // Right rounded shoulder back to the top edge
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

    return path;
  }

  @override
  bool shouldRepaint(covariant _CurvedNotchBarPainter oldDelegate) {
    return oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.barColor != barColor ||
        oldDelegate.borderColor != borderColor;
  }
}
