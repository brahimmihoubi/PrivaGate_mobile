import 'package:himayagate_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:himayagate_mobile/features/auth/data/models/auth_user_model.dart';

/// Canonical synthetic Algerian bank demo profiles (SRS Section 8.B).
class AuthMockDataSource {
  static const List<AuthUserModel> demoAccounts = [
    AuthUserModel(
      id: 101,
      name: 'Amine Benali (Sandbox)',
      email: 'analyst@bna-demo.dz',
      role: 'bank_analyst',
      institutionName: 'BNA — Sandbox Demo',
      institutionCode: 'BNA-DZ',
      ipRange: '41.111.18.0/24',
      isSimulatedSession: true,
    ),
    AuthUserModel(
      id: 102,
      name: 'Meriem Khelifi (Sandbox)',
      email: 'compliance@cpa-demo.dz',
      role: 'bank_analyst',
      institutionName: 'CPA — Sandbox Demo',
      institutionCode: 'CPA-DZ',
      ipRange: '105.235.42.0/24',
      isSimulatedSession: true,
    ),
    AuthUserModel(
      id: 103,
      name: 'Yacine Boudiaf (Sandbox)',
      email: 'ops@agb-demo.dz',
      role: 'bank_employee',
      institutionName: 'AGB — Sandbox Demo',
      institutionCode: 'AGB-DZ',
      ipRange: '197.200.14.0/24',
      isSimulatedSession: true,
    ),
  ];

  Future<AuthRemoteLoginResult> login({
    required String email,
    String? institutionCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final normalizedCode = institutionCode?.toUpperCase();
    final matched = demoAccounts.firstWhere(
      (u) =>
          (normalizedCode != null && u.institutionCode == normalizedCode) ||
          u.email.toLowerCase() == email.trim().toLowerCase(),
      orElse: () => AuthUserModel(
        id: 101,
        name: email.contains('@')
            ? '${email.split('@').first} (Sandbox)'
            : 'Bank Analyst (Sandbox)',
        email: email.trim().isEmpty ? 'analyst@bna-demo.dz' : email.trim(),
        role: 'bank_analyst',
        institutionName: 'BNA — Sandbox Demo',
        institutionCode: 'BNA-DZ',
        ipRange: '41.111.18.0/24',
        isSimulatedSession: true,
      ),
    );

    return AuthRemoteLoginResult(
      token: 'demo-sanctum-token-${matched.institutionCode.toLowerCase()}',
      user: matched,
    );
  }
}
