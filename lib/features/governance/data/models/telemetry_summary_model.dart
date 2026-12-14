import 'package:himayagate_mobile/features/governance/data/models/institution_model.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/telemetry_summary.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class GovernanceTelemetryModel extends GovernanceTelemetry {
  const GovernanceTelemetryModel({
    required super.protectionEnabled,
    required super.source,
    required super.label,
    required super.summary,
    required super.institutions,
  });

  factory GovernanceTelemetryModel.fromJson(
    Map<String, dynamic> json, {
    DataSourceType fallbackSource = DataSourceType.live,
  }) {
    final summaryMap =
        (json['summary'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final rawInstitutions =
        (json['institutions'] as List<dynamic>?) ?? const [];

    final institutions = rawInstitutions
        .whereType<Map<String, dynamic>>()
        .map(InstitutionModel.fromJson)
        .toList();

    final summary = TelemetrySummary(
      activeInstitutions:
          (summaryMap['active_institutions'] as num?)?.toInt() ??
              institutions.where((i) => i.isActive).length,
      suspendedInstitutions:
          (summaryMap['suspended_institutions'] as num?)?.toInt() ??
              institutions.where((i) => !i.isActive).length,
      requestsToday: (summaryMap['requests_today'] as num?)?.toInt() ?? 0,
      entitiesShieldedToday:
          (summaryMap['entities_shielded_today'] as num?)?.toInt() ?? 0,
      piiLeaksLogged: (summaryMap['pii_leaks_logged'] as num?)?.toInt() ?? 0,
      avgRustLatencyMs:
          (summaryMap['avg_rust_latency_ms'] as num?)?.toDouble() ?? 0.0,
    );

    return GovernanceTelemetryModel(
      protectionEnabled: (json['protection_enabled'] as bool?) ?? true,
      source: json['source'] != null
          ? DataSourceType.fromApi(json['source'] as String?)
          : fallbackSource,
      label: (json['label'] as String?) ?? 'National Oversight Telemetry',
      summary: summary,
      institutions: institutions,
    );
  }
}
