import 'package:equatable/equatable.dart';

/// Authenticated bank staff profile returned by `/api/v1/auth/me` or `/api/v1/auth/login`.
class AuthUser extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;
  final String institutionName;
  final String institutionCode;
  final String ipRange;
  final bool isSimulatedSession;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.institutionName,
    required this.institutionCode,
    required this.ipRange,
    this.isSimulatedSession = false,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        institutionName,
        institutionCode,
        ipRange,
        isSimulatedSession,
      ];
}
