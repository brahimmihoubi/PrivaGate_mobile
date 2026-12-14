import 'package:himayagate_mobile/features/governance/data/models/institution_model.dart';
import 'package:himayagate_mobile/features/governance/data/models/telemetry_summary_model.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/telemetry_summary.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Canonical Mock Fallback DataSource matching SRS Section 8.B 1:1.
class GovernanceMockDataSource {
  bool _protectionEnabled = true;

  final List<InstitutionModel> _institutions = [
    const InstitutionModel(
      id: 1,
      name: 'BNA — Sandbox Demo',
      code: 'BNA-DZ',
      status: 'active',
      ipRange: '41.111.18.0/24',
      reqToday: 6420,
      dailyQuota: 10000,
      defaultMode: 'balanced',
    ),
    const InstitutionModel(
      id: 2,
      name: 'CPA — Sandbox Demo',
      code: 'CPA-DZ',
      status: 'active',
      ipRange: '105.235.42.0/24',
      reqToday: 4890,
      dailyQuota: 10000,
      defaultMode: 'balanced',
    ),
    const InstitutionModel(
      id: 3,
      name: 'AGB — Sandbox Demo',
      code: 'AGB-DZ',
      status: 'active',
      ipRange: '197.200.14.0/24',
      reqToday: 3510,
      dailyQuota: 8000,
      defaultMode: 'strict',
    ),
    const InstitutionModel(
      id: 4,
      name: 'Banque Pilote — Suspended',
      code: 'PIL-DZ',
      status: 'suspended',
      ipRange: '41.107.9.0/24',
      reqToday: 0,
      dailyQuota: 5000,
      defaultMode: 'balanced',
    ),
  ];

  Future<GovernanceTelemetryModel> getTelemetry() async {
    await Future<void>.delayed(const Duration(milliseconds: 140));
    final activeCount = _institutions.where((i) => i.isActive).length;
    final suspendedCount = _institutions.length - activeCount;

    return GovernanceTelemetryModel(
      protectionEnabled: _protectionEnabled,
      source: DataSourceType.mockFallback,
      label: 'Simulated National Demo Telemetry (Synthetic)',
      summary: TelemetrySummary(
        activeInstitutions: activeCount,
        suspendedInstitutions: suspendedCount,
        requestsToday: 14820,
        entitiesShieldedToday: 52410,
        piiLeaksLogged: 0,
        avgRustLatencyMs: 2.6,
      ),
      institutions: List<Institution>.unmodifiable(_institutions),
    );
  }

  Future<bool> toggleGateway({required bool enabled}) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _protectionEnabled = enabled;
    return _protectionEnabled;
  }

  Future<InstitutionModel> updateInstitutionStatus({
    required int institutionId,
    required String status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final idx = _institutions.indexWhere((i) => i.id == institutionId);
    if (idx == -1) {
      return InstitutionModel(
        id: institutionId,
        name: 'Institution #$institutionId',
        code: 'DZ-$institutionId',
        status: status,
        ipRange: '41.111.18.0/24',
        reqToday: 0,
        dailyQuota: 5000,
        defaultMode: 'balanced',
      );
    }

    final current = _institutions[idx];
    final updated = InstitutionModel(
      id: current.id,
      name: current.name,
      code: current.code,
      status: status,
      ipRange: current.ipRange,
      reqToday: current.reqToday,
      dailyQuota: current.dailyQuota,
      defaultMode: current.defaultMode,
    );
    _institutions[idx] = updated;
    return updated;
  }
}
