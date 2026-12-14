import 'package:dio/dio.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/auth/data/models/auth_user_model.dart';

class AuthRemoteLoginResult {
  final String token;
  final AuthUserModel user;

  const AuthRemoteLoginResult({required this.token, required this.user});
}

abstract class AuthRemoteDataSource {
  Future<AuthRemoteLoginResult> login({
    required String email,
    required String password,
  });

  Future<AuthUserModel> getMe();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  const AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthRemoteLoginResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.authLogin,
        data: {
          'email': email.trim(),
          'password': password,
          'device_name': 'himayagate-mobile-flutter',
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final token = (body['token'] as String?) ??
          (body['access_token'] as String?) ??
          '';
      if (token.isEmpty) {
        throw const ServerException('Missing Sanctum token in auth response.');
      }

      return AuthRemoteLoginResult(
        token: token,
        user: AuthUserModel.fromJson(body, isSimulatedSession: false),
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<AuthUserModel> getMe() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.authMe,
      );
      return AuthUserModel.fromJson(
        response.data ?? <String, dynamic>{},
        isSimulatedSession: false,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  AppException _mapDioException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final serverMsg = (data is Map<String, dynamic>)
        ? (data['message'] as String?)
        : null;

    if (status == 401 || status == 422) {
      return UnauthorizedException(
        serverMsg ?? 'Invalid email or password.',
      );
    }
    if (status == 403) {
      return InstitutionSuspendedException(
        serverMsg ??
            'Your institution is currently suspended by the National Oversight Console.',
      );
    }
    if (status == 503) {
      return GatewayDisabledException(
        serverMsg ?? 'HimayaGate gateway is disabled.',
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError ||
        status == 404 ||
        status == 502) {
      return const NetworkException();
    }
    return ServerException(
      serverMsg ?? 'Authentication service error.',
      statusCode: status,
    );
  }
}
