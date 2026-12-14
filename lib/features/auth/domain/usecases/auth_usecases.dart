import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:himayagate_mobile/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase implements UseCase<AuthUser, LoginParams> {
  final AuthRepository repository;

  const LoginUseCase(this.repository);

  @override
  Future<Either<Failure, AuthUser>> call(LoginParams params) {
    return repository.login(
      email: params.email,
      password: params.password,
    );
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class LoginDemoUseCase implements UseCase<AuthUser, String> {
  final AuthRepository repository;

  const LoginDemoUseCase(this.repository);

  @override
  Future<Either<Failure, AuthUser>> call(String institutionCode) {
    return repository.loginDemo(institutionCode: institutionCode);
  }
}

class GetCurrentUserUseCase implements UseCase<AuthUser?, NoParams> {
  final AuthRepository repository;

  const GetCurrentUserUseCase(this.repository);

  @override
  Future<Either<Failure, AuthUser?>> call(NoParams params) {
    return repository.getCurrentUser();
  }
}

class LogoutUseCase implements UseCase<Unit, NoParams> {
  final AuthRepository repository;

  const LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return repository.logout();
  }
}
