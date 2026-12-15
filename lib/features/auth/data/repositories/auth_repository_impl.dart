import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/core/network/token_storage.dart';
import 'package:privagate_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:privagate_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:privagate_mobile/features/auth/data/models/auth_user_model.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthMockDataSource mockDataSource;
  final TokenStorage tokenStorage;
  final RuntimeConfig? runtimeConfig;
  final ApiMode? _fixedApiMode;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.mockDataSource,
    required this.tokenStorage,
    this.runtimeConfig,
    ApiMode? apiMode,
  }) : _fixedApiMode = apiMode;

  ApiMode get apiMode =>
      _fixedApiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode;

  @override
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return const Left(
        ValidationFailure('Please enter both your institutional email and password.'),
      );
    }

    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      final mockResult = await mockDataSource.login(email: email);
      await _persistSession(mockResult);
      return Right(mockResult.user);
    }

    try {
      final remoteResult = await remoteDataSource.login(
        email: email,
        password: password,
      );
      await _persistSession(remoteResult);
      return Right(remoteResult.user);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on InstitutionSuspendedException catch (e) {
      return Left(InstitutionSuspendedFailure(e.message));
    } on GatewayDisabledException catch (e) {
      return Left(GatewayDisabledFailure(e.message));
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        final mockResult = await mockDataSource.login(email: email);
        await _persistSession(mockResult);
        return Right(mockResult.user);
      }
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> loginDemo({
    required String institutionCode,
  }) async {
    final mockResult = await mockDataSource.login(
      email: '',
      institutionCode: institutionCode,
    );
    await _persistSession(mockResult);
    return Right(mockResult.user);
  }

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async {
    final token = tokenStorage.getToken();
    final cachedProfile = tokenStorage.getUserProfile();

    if (token == null || token.isEmpty) {
      return const Right(null);
    }

    if (token.startsWith('demo-sanctum-token-') ||
        apiMode == ApiMode.mock ||
        apiMode == ApiMode.offline) {
      if (cachedProfile != null) {
        return Right(
          AuthUserModel.fromJson(cachedProfile, isSimulatedSession: true),
        );
      }
      return const Right(null);
    }

    try {
      final user = await remoteDataSource.getMe();
      await tokenStorage.saveUserProfile(user.toJson());
      return Right(user);
    } on UnauthorizedException {
      await tokenStorage.clear();
      return const Right(null);
    } on NetworkException {
      if (apiMode == ApiMode.hybrid && cachedProfile != null) {
        return Right(
          AuthUserModel.fromJson(cachedProfile, isSimulatedSession: true),
        );
      }
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    await tokenStorage.clear();
    return const Right(unit);
  }

  Future<void> _persistSession(AuthRemoteLoginResult result) async {
    await tokenStorage.saveToken(result.token);
    await tokenStorage.saveUserProfile(result.user.toJson());
  }
}
