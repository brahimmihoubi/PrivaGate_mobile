import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';

class AuditLogEntryModel extends AuditLogEntry {
  const AuditLogEntryModel({
    required super.timestamp,
    required super.requestUuid,
    required super.bank,
    required super.channel,
    required super.sourceIp,
    required super.mode,
    required super.action,
    required super.counts,
    required super.latencyMs,
    required super.rawPiiStored,
  });

  factory AuditLogEntryModel.fromJson(Map<String, dynamic> json) {
    final rawCounts =
        (json['counts'] as Map<String, dynamic>?) ??
        (json['entity_counts_json'] as Map<String, dynamic>?) ??
        const {};
    final counts = rawCounts.map(
      (k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0),
    );

    return AuditLogEntryModel(
      timestamp: (json['timestamp'] as String?) ??
          (json['created_at'] as String?) ??
          '',
      requestUuid: (json['request_uuid'] as String?) ?? 'req-unknown',
      bank: (json['bank'] as String?) ?? 'BNA-DZ',
      channel: (json['channel'] as String?) ??
          (json['source_channel'] as String?) ??
          'mobile',
      sourceIp: (json['source_ip'] as String?) ?? '41.111.18.42',
      mode: (json['mode'] as String?) ?? 'balanced',
      action: (json['action'] as String?) ?? 'protected',
      counts: counts,
      latencyMs: (json['latency_ms'] as num?)?.toDouble() ?? 0.0,
      rawPiiStored: (json['raw_pii_stored'] as bool?) ?? false,
    );
  }
}
