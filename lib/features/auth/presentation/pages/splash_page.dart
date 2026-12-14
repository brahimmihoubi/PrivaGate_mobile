import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/network/dio_client.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Screen 1 — Fast 1.2s Functional Splash Screen with silent `/health` probe.
///
/// Designed around PrivaGate's Midnight Obsidian (`#09131F`) & Cyber Teal
/// (`#0D9488`) identity with two-zone editorial composition, subtle ambient
/// radial depth, staggered entrance choreography, and a bottom-anchored
/// sovereign trust footer.
class SplashPage extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration minDuration;

  const SplashPage({
    super.key,
    required this.onFinished,
    this.minDuration = const Duration(milliseconds: 1200),
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _emblemScale;
  late final Animation<double> _emblemOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _footerOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _emblemScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.50, curve: Curves.easeOutCubic),
      ),
    );
    _emblemOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
    );

    _titleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.65, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.20, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.80, curve: Curves.easeOut),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _footerOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.95, curve: Curves.easeOut),
    );

    _controller.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      Future<void>.delayed(widget.minDuration),
      if (sl.isRegistered<DioClient>()) sl<DioClient>().probeHealth(),
    ]);
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.sovereignNavyLight,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.sovereignNavy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Midnight Obsidian vertical depth gradient
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.sovereignNavy,
                    Color(0xFF0C192A),
                    AppColors.sovereignNavyLight,
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),

            // 2. Subtle Cyber Teal radial halo + faint concentric shield rings
            const Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SplashAtmospherePainter(),
                ),
              ),
            ),

            // 3. Two-zone editorial layout: Optical-center Hero + Anchored Footer
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 5),

                    // Hero Brand Lockup
                    FadeTransition(
                      opacity: _emblemOpacity,
                      child: ScaleTransition(
                        scale: _emblemScale,
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.protectionCobalt.withValues(alpha: 0.26),
                                AppColors.protectionCobalt.withValues(alpha: 0.10),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: AppColors.protectionCobalt
                                  .withValues(alpha: 0.55),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.protectionCobalt
                                    .withValues(alpha: 0.22),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: Colors.white,
                            size: 44,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    FadeTransition(
                      opacity: _titleOpacity,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: const Text(
                          'PRIVAGATE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    FadeTransition(
                      opacity: _subtitleOpacity,
                      child: SlideTransition(
                        position: _subtitleSlide,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Protect Before You Share',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.protectionCobalt,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'البوابة الوطنية لحماية البيانات البنكية',
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.protectionCobalt,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 6),

                    // Bottom-Anchored Progress & Sovereign Trust Footer
                    FadeTransition(
                      opacity: _footerOpacity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 132,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: const LinearProgressIndicator(
                                minHeight: 3,
                                backgroundColor: Color(0xFF1B2E46),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.protectionCobalt,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Initializing secure gateway…',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 12,
                                color: AppColors.protectionCobalt
                                    .withValues(alpha: 0.85),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'LAW 18-07 • SOVEREIGN BANKING GATEWAY',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a soft Cyber Teal radial glow and subtle concentric rings centered
/// behind the hero emblem at optical center (~43% vertical height).
class _SplashAtmospherePainter extends CustomPainter {
  const _SplashAtmospherePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final glowRadius = size.width * 0.62;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.protectionCobalt.withValues(alpha: 0.14),
          AppColors.protectionCobalt.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));

    canvas.drawCircle(center, glowRadius, glowPaint);

    // Subtle concentric shield/radar rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final radii = [86.0, 140.0, 198.0];
    final alphas = [0.09, 0.055, 0.03];

    for (var i = 0; i < radii.length; i++) {
      ringPaint.color = AppColors.protectionCobalt.withValues(alpha: alphas[i]);
      canvas.drawCircle(center, radii[i], ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashAtmospherePainter oldDelegate) => false;
}
