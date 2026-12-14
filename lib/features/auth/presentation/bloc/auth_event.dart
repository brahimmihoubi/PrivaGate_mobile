import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthDemoLoginRequested extends AuthEvent {
  final String institutionCode;

  const AuthDemoLoginRequested({required this.institutionCode});

  @override
  List<Object?> get props => [institutionCode];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
