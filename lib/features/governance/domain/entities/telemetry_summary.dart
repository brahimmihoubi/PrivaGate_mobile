import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class TelemetrySummary extends Equatable {
  final int activeInstitutions;
  final int suspendedInstitutions;
  final int requestsToday;
  final int entitiesShieldedToday;
  final int piiLeaksLogged;
  final double avgRustLatencyMs;

  const TelemetrySummary({
    required this.activeInstitutions,
    required this.suspendedInstitutions,
    required this.requestsToday,
    required this.entitiesShieldedToday,
    required this.piiLeaksLogged,
    required this.avgRustLatencyMs,
  });

  TelemetrySummary copyWith({
    int? activeInstitutions,
    int? suspendedInstitutions,
  }) {
    return TelemetrySummary(
      activeInstitutions: activeInstitutions ?? this.activeInstitutions,
      suspendedInstitutions:
          suspendedInstitutions ?? this.suspendedInstitutions,
      requestsToday: requestsToday,
      entitiesShieldedToday: entitiesShieldedToday,
      piiLeaksLogged: piiLeaksLogged,
      avgRustLatencyMs: avgRustLatencyMs,
    );
  }

  @override
  List<Object?> get props => [
        activeInstitutions,
        suspendedInstitutions,
        requestsToday,
        entitiesShieldedToday,
        piiLeaksLogged,
        avgRustLatencyMs,
      ];
}

class GovernanceTelemetry extends Equatable {
  final bool protectionEnabled;
  final DataSourceType source;
  final String label;
  final TelemetrySummary summary;
  final List<Institution> institutions;

  const GovernanceTelemetry({
    required this.protectionEnabled,
    required this.source,
    required this.label,
    required this.summary,
    required this.institutions,
  });

  GovernanceTelemetry copyWith({
    bool? protectionEnabled,
    TelemetrySummary? summary,
    List<Institution>? institutions,
  }) {
    return GovernanceTelemetry(
      protectionEnabled: protectionEnabled ?? this.protectionEnabled,
      source: source,
      label: label,
      summary: summary ?? this.summary,
      institutions: institutions ?? this.institutions,
    );
  }

  @override
  List<Object?> get props => [
        protectionEnabled,
        source,
        label,
        summary,
        institutions,
      ];
}
