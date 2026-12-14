import 'package:himayagate_mobile/features/auth/domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    required super.institutionName,
    required super.institutionCode,
    required super.ipRange,
    super.isSimulatedSession = false,
  });

  factory AuthUserModel.fromJson(
    Map<String, dynamic> json, {
    bool isSimulatedSession = false,
  }) {
    final userMap = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : json;
    final institution = (userMap['institution'] is Map<String, dynamic>)
        ? userMap['institution'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AuthUserModel(
      id: (userMap['id'] as num?)?.toInt() ?? 1,
      name: (userMap['name'] as String?) ?? 'Bank Analyst',
      email: (userMap['email'] as String?) ?? 'analyst@bna-demo.dz',
      role: (userMap['role'] as String?) ?? 'bank_analyst',
      institutionName: (institution['name'] as String?) ??
          (userMap['institution_name'] as String?) ??
          'BNA — Sandbox Demo',
      institutionCode: (institution['code'] as String?) ??
          (userMap['institution_code'] as String?) ??
          'BNA-DZ',
      ipRange: (institution['ip_range'] as String?) ??
          (userMap['ip_range'] as String?) ??
          '41.111.18.0/24',
      isSimulatedSession:
          (userMap['is_simulated_session'] as bool?) ?? isSimulatedSession,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'institution_name': institutionName,
        'institution_code': institutionCode,
        'ip_range': ipRange,
        'is_simulated_session': isSimulatedSession,
      };
}
