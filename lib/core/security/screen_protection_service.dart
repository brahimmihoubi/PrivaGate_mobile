import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Manages native screen-capture blocking (`FLAG_SECURE` on Android) and
/// notifies listeners when sensitive views (`Raw` diff, `Rehydrate`, `Login`)
/// require app-switcher obfuscation.
class ScreenProtectionService {
  ScreenProtectionService._();

  static const MethodChannel _channel = MethodChannel('dz.privagate/security');
  static final ValueNotifier<int> _sensitiveDepth = ValueNotifier<int>(0);

  static ValueListenable<int> get sensitiveDepth => _sensitiveDepth;
  static bool get isProtected => _sensitiveDepth.value > 0;

  static Future<void> pushSensitiveScope() async {
    _sensitiveDepth.value = _sensitiveDepth.value + 1;
    if (_sensitiveDepth.value == 1) {
      await _setNativeSecureFlag(true);
    }
  }

  static Future<void> popSensitiveScope() async {
    final next = _sensitiveDepth.value - 1;
    _sensitiveDepth.value = next < 0 ? 0 : next;
    if (_sensitiveDepth.value == 0) {
      await _setNativeSecureFlag(false);
    }
  }

  static Future<void> _setNativeSecureFlag(bool enabled) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>(
        'setSecureFlag',
        <String, Object?>{'enabled': enabled},
      );
    } catch (_) {
      // Safe no-op in widget tests or platforms without channel handler.
    }
  }
}

/// Automatically activates `ScreenProtectionService` while mounted.
mixin SensitiveScreenMixin<T extends StatefulWidget> on State<T> {
  bool _securePushed = false;

  bool get isSensitiveActive => true;

  @override
  void initState() {
    super.initState();
    if (isSensitiveActive) {
      _securePushed = true;
      unawaited(ScreenProtectionService.pushSensitiveScope());
    }
  }

  void updateSensitiveState(bool active) {
    if (active && !_securePushed) {
      _securePushed = true;
      unawaited(ScreenProtectionService.pushSensitiveScope());
    } else if (!active && _securePushed) {
      _securePushed = false;
      unawaited(ScreenProtectionService.popSensitiveScope());
    }
  }

  @override
  void dispose() {
    if (_securePushed) {
      _securePushed = false;
      unawaited(ScreenProtectionService.popSensitiveScope());
    }
    super.dispose();
  }
}

/// Obsidian privacy blur overlay shown in the OS app-switcher (`inactive` /
/// `paused`) whenever a sensitive screen is active.
class PrivacyAppSwitcherGuard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onAppDetached;

  const PrivacyAppSwitcherGuard({
    super.key,
    required this.child,
    this.onAppDetached,
  });

  @override
  State<PrivacyAppSwitcherGuard> createState() =>
      _PrivacyAppSwitcherGuardState();
}

class _PrivacyAppSwitcherGuardState extends State<PrivacyAppSwitcherGuard>
    with WidgetsBindingObserver {
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      widget.onAppDetached?.call();
    }
    final shouldObscure = (state == AppLifecycleState.inactive ||
            state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden) &&
        ScreenProtectionService.isProtected;
    if (shouldObscure != _obscured && mounted) {
      setState(() => _obscured = shouldObscure);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_obscured)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: ColoredBox(
                color: AppColors.sovereignNavy.withValues(alpha: 0.92),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'PRIVAGATE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          decoration: TextDecoration.none,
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
