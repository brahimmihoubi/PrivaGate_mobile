import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Step 1 OpenCV Scan alignment frame with a continuous 1500ms top-to-bottom
/// laser sweep isolated inside a [RepaintBoundary].
class ShieldScanLaserFrame extends StatefulWidget {
  final bool gridEnabled;

  const ShieldScanLaserFrame({super.key, required this.gridEnabled});

  @override
  State<ShieldScanLaserFrame> createState() => _ShieldScanLaserFrameState();
}

class _ShieldScanLaserFrameState extends State<ShieldScanLaserFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laserController;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: AppMotion.scanLaserLoop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _laserController.stop();
      _laserController.value = 0.5;
    } else if (!_laserController.isAnimating) {
      _laserController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;

    return Container(
      height: 230,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sovereignNavyLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: c.verified.withValues(alpha: 0.7),
          width: 1.8,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            if (widget.gridEnabled)
              Positioned.fill(
                child: CustomPaint(painter: _ScanGridPainter()),
              ),
            Center(
              child: Container(
                width: 186,
                height: 186,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXTRAIT DE COMPTE CCP',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: c.primaryInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 6,
                      width: 110,
                      color: c.hairlineBorder,
                    ),
                    const SizedBox(height: 10),
                    const _ScanTagChip(label: 'NOM'),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ScanTagChip(label: 'CCP'),
                        _ScanTagChip(label: 'RIB'),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      height: 5,
                      width: 140,
                      color: c.hairlineBorder,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 5,
                      width: 90,
                      color: c.hairlineBorder,
                    ),
                  ],
                ),
              ),
            ),
            // Animated laser sweep isolated in its own RepaintBoundary
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _laserController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _LaserSweepPainter(
                          progress: _laserController.value,
                          color: c.verified,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanTagChip extends StatelessWidget {
  final String label;

  const _ScanTagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: c.verifiedSoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.verified),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: c.verified),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: c.primaryInk,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LaserSweepPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _LaserSweepPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final y = 14 + (size.height - 28) * progress;
    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.24),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, y - 14, size.width, 28));
    canvas.drawRect(Rect.fromLTWH(0, y - 14, size.width, 28), glowPaint);

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(10, y), Offset(size.width - 10, y), linePaint);
  }

  @override
  bool shouldRepaint(covariant _LaserSweepPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _ScanGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
