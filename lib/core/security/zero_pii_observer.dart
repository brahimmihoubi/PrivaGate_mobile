import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Zero-PII [BlocObserver] & global error handler (OWASP MASVS L2).
///
/// Never logs raw event/state payloads or user text; strips potential
/// sensitive banking numbers (RIB/NIN/CARD/phones) before printing diagnostics.
class ZeroPiiBlocObserver extends BlocObserver {
  const ZeroPiiBlocObserver();

  static final RegExp _digitRunRegex = RegExp(r'\b\d{8,20}\b');

  static String sanitize(Object? input) {
    final text = input?.toString() ?? '';
    return text.replaceAll(_digitRunRegex, '[REDACTED_NUM]');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint(
        '[ZeroPiiBlocObserver] ${bloc.runtimeType}: ${sanitize(error)}',
      );
    }
    super.onError(bloc, error, stackTrace);
  }
}

/// Installs global Flutter/Dart error handlers that never surface raw PII.
void installZeroPiiErrorHandlers() {
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      debugPrint(
        '[PrivaGateError] ${ZeroPiiBlocObserver.sanitize(details.exception)}',
      );
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    if (kDebugMode) {
      debugPrint(
        '[PrivaGatePlatformError] ${ZeroPiiBlocObserver.sanitize(error)}',
      );
    }
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return const Material(
      color: AppColors.slateSurface,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Unable to display this section safely.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.sovereignNavy,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  };
}
