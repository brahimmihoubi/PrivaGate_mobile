import 'package:dio/dio.dart';
import 'package:himayagate_mobile/core/network/token_storage.dart';

/// Injects the Laravel Sanctum Bearer token and enforces Zero-PII HTTP hygiene.
///
/// Request and response bodies are NEVER logged to avoid leaking customer PII
/// into device logs (Law 18-07 / ANPDP compliance).
class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;

  AuthInterceptor(this._tokenStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStorage.getToken();
    options.headers['Accept'] = 'application/json';
    options.headers['X-Client-Channel'] = 'mobile';

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Clear stale Sanctum token on 401 so UI prompts re-authentication.
    if (err.response?.statusCode == 401) {
      _tokenStorage.clear();
    }
    handler.next(err);
  }
}
