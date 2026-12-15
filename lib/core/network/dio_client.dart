import 'package:dio/dio.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/network/auth_interceptor.dart';

/// Configured [Dio] client for `privagate-web-laravel` (`/api/v1`).
///
/// - Dynamically applies [RuntimeConfig.baseUrl] and timeout before every
///   request so switching gateway URLs at runtime works immediately.
/// - Uses a strict 2000 ms timeout in [ApiMode.hybrid] so offline/unreachable
///   gateways fall back cleanly without freezing the UI.
/// - Intentionally omits `LogInterceptor` body logging (Zero-PII policy).
class DioClient {
  final Dio dio;
  final RuntimeConfig? runtimeConfig;

  DioClient({
    required AuthInterceptor authInterceptor,
    this.runtimeConfig,
    String? baseUrl,
    ApiMode? apiMode,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? runtimeConfig?.baseUrl ?? ApiConstants.baseUrl,
            connectTimeout: (apiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode) ==
                    ApiMode.hybrid
                ? ApiConstants.hybridTimeout
                : ApiConstants.liveTimeout,
            receiveTimeout: (apiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode) ==
                    ApiMode.hybrid
                ? ApiConstants.hybridTimeout
                : ApiConstants.liveTimeout,
            sendTimeout: (apiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode) ==
                    ApiMode.hybrid
                ? ApiConstants.hybridTimeout
                : ApiConstants.liveTimeout,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (runtimeConfig != null) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.baseUrl = runtimeConfig!.baseUrl;
            final customTimeout = options.extra['customTimeout'] as Duration?;
            final timeout = customTimeout ??
                (runtimeConfig!.apiMode == ApiMode.hybrid
                    ? ApiConstants.hybridTimeout
                    : ApiConstants.liveTimeout);
            options.connectTimeout = timeout;
            options.receiveTimeout = timeout;
            options.sendTimeout = timeout;
            handler.next(options);
          },
        ),
      );
    }
    dio.interceptors.add(authInterceptor);
  }

  /// Lightweight liveness probe against `GET /api/v1/health` (1000 ms timeout).
  Future<bool> probeHealth() async {
    if (runtimeConfig?.apiMode == ApiMode.offline) {
      runtimeConfig?.updateHealthStatus(
        isLive: false,
        message: 'Air-gapped Offline engine active (zero network)',
      );
      return false;
    }
    if (runtimeConfig?.apiMode == ApiMode.mock) {
      runtimeConfig?.updateHealthStatus(
        isLive: false,
        message: 'Mock Demo mode active',
      );
      return false;
    }

    try {
      const probeTimeout = Duration(milliseconds: 1000);
      final response = await dio.get<dynamic>(
        ApiConstants.health,
        options: Options(
          sendTimeout: probeTimeout,
          receiveTimeout: probeTimeout,
          extra: const {'customTimeout': probeTimeout},
        ),
      );
      final ok = response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      runtimeConfig?.updateHealthStatus(
        isLive: ok,
        message: ok
            ? 'Connected to ${runtimeConfig?.baseUrl ?? ApiConstants.baseUrl}'
            : 'Gateway returned HTTP ${response.statusCode}',
      );
      return ok;
    } catch (_) {
      runtimeConfig?.updateHealthStatus(
        isLive: false,
        message: 'Gateway unreachable — Hybrid Mock Fallback active',
      );
      return false;
    }
  }
}
