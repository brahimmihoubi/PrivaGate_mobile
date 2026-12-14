import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class AuditLogEntry extends Equatable {
  final String timestamp;
  final String requestUuid;
  final String bank;
  final String channel;
  final String sourceIp;
  final String mode;
  final String action;
  final Map<String, int> counts;
  final double latencyMs;
  final bool rawPiiStored;

  const AuditLogEntry({
    required this.timestamp,
    required this.requestUuid,
    required this.bank,
    required this.channel,
    required this.sourceIp,
    required this.mode,
    required this.action,
    required this.counts,
    required this.latencyMs,
    required this.rawPiiStored,
  });

  int get totalMasked =>
      counts.values.fold<int>(0, (sum, count) => sum + count);

  /// Serializes metadata-only fields for Zero-PII live log search verification.
  String toSearchableMetadataString() =>
      '$timestamp $requestUuid $bank $channel $sourceIp $mode $action ${counts.toString()} $latencyMs $rawPiiStored';

  @override
  List<Object?> get props => [
        timestamp,
        requestUuid,
        bank,
        channel,
        sourceIp,
        mode,
        action,
        counts,
        latencyMs,
        rawPiiStored,
      ];
}

class AuditLogsResult extends Equatable {
  final List<AuditLogEntry> entries;
  final DataSourceType source;

  const AuditLogsResult({
    required this.entries,
    required this.source,
  });

  @override
  List<Object?> get props => [entries, source];
}
