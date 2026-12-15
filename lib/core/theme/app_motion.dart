import 'package:flutter/material.dart';

/// Centralized animation timings & curves for PrivaGate Mobile.
///
/// Always pass [BuildContext] to [duration] so users with system Reduced Motion
/// enabled (`MediaQuery.disableAnimationsOf(context)`) receive `Duration.zero`.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration navBarGlide = Duration(milliseconds: 200);
  static const Duration appBarTitle = Duration(milliseconds: 180);
  static const Duration stepProgress = Duration(milliseconds: 260);
  static const Duration stepSlide = Duration(milliseconds: 260);
  static const Duration engineStagger = Duration(milliseconds: 150);
  static const Duration certificateReveal = Duration(milliseconds: 320);
  static const Duration errorShake = Duration(milliseconds: 240);
  static const Duration scanLaserLoop = Duration(milliseconds: 1500);

  static const Curve easeOut = Curves.easeOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeInOutCubic = Curves.easeInOutCubic;

  /// Returns [Duration.zero] when Reduced Motion is active on the device.
  static Duration duration(BuildContext context, Duration base) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return base;
  }
}
