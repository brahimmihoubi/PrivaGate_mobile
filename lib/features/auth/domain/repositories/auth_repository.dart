import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthUser>> loginDemo({
    required String institutionCode,
  });

  Future<Either<Failure, AuthUser?>> getCurrentUser();

  Future<Either<Failure, Unit>> logout();
}
