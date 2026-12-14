import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/network/dio_client.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_logo_badge.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Screen 1 — Clean minimal white Splash Screen with silent `/health` probe.
class SplashPage extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration minDuration;

  const SplashPage({
    super.key,
    required this.onFinished,
    this.minDuration = const Duration(milliseconds: 750),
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
  late final Animation<double> _loaderOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _emblemScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.52, curve: Curves.easeOutCubic),
      ),
    );
    _emblemOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _titleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.68, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.68, curve: Curves.easeOutCubic),
      ),
    );

    _loaderOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.92, curve: Curves.easeOut),
    );

    _controller.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Run /health probe asynchronously so an unreachable IP never blocks startup.
    if (sl.isRegistered<DioClient>()) {
      unawaited(sl<DioClient>().probeHealth());
    }
    await Future<void>.delayed(widget.minDuration);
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
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 5),

                  FadeTransition(
                    opacity: _emblemOpacity,
                    child: ScaleTransition(
                      scale: _emblemScale,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(88 * 0.26),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.sovereignNavy
                                  .withValues(alpha: 0.14),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const PrivagateLogoBadge(size: 88),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  FadeTransition(
                    opacity: _titleOpacity,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: const Text(
                        'PRIVAGATE',
                        style: TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.2,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 6),

                  FadeTransition(
                    opacity: _loaderOpacity,
                    child: SizedBox(
                      width: 132,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: const LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: AppColors.slateBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.protectionCobalt,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
