import 'package:himayagate_mobile/features/protection/data/models/detected_span_model.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class ProtectionResultModel extends ProtectionResult {
  const ProtectionResultModel({
    required super.requestId,
    required super.source,
    required super.mode,
    required super.languageDetected,
    required super.latencyMs,
    required super.vaultToken,
    required super.protectedText,
    super.strictOvermaskedText,
    required super.spans,
    required super.countsByType,
    required super.preservedContext,
    required super.overMaskingWarnings,
    super.sourceFileName,
  });

  factory ProtectionResultModel.fromJson(
    Map<String, dynamic> json, {
    DataSourceType? fallbackSource,
    String? sourceFileName,
  }) {
    final rawSpans = (json['spans'] as List<dynamic>?) ?? const [];
    final spans = rawSpans
        .whereType<Map<String, dynamic>>()
        .map(DetectedSpanModel.fromJson)
        .toList();

    final rawCounts =
        (json['counts_by_type'] as Map<String, dynamic>?) ?? const {};
    final countsByType = rawCounts.map(
      (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 0),
    );

    final preservedContext = ((json['preserved_context'] as List<dynamic>?) ??
            const [])
        .map((e) => e.toString())
        .toList();

    final warnings = ((json['over_masking_warnings'] as List<dynamic>?) ??
            const [])
        .map((e) => e.toString())
        .toList();

    final resolvedSource = json['source'] != null
        ? DataSourceType.fromApi(json['source'] as String?)
        : (fallbackSource ?? DataSourceType.live);

    return ProtectionResultModel(
      requestId: (json['request_id'] as String?) ?? 'req-live-unknown',
      source: resolvedSource,
      mode: ProtectionMode.fromApi(json['mode'] as String?),
      languageDetected: (json['language_detected'] as String?) ?? 'mixed',
      latencyMs: (json['latency_ms'] as num?)?.toDouble() ?? 0.0,
      vaultToken: (json['vault_token'] as String?) ?? '',
      protectedText: (json['protected_text'] as String?) ?? '',
      strictOvermaskedText: json['strict_overmasked_text'] as String?,
      spans: spans,
      countsByType: countsByType,
      preservedContext: preservedContext,
      overMaskingWarnings: warnings,
      sourceFileName: sourceFileName ?? json['source_file_name'] as String?,
    );
  }
}

class RehydrateResultModel extends RehydrateResult {
  const RehydrateResultModel({
    required super.restoredText,
    required super.tokensRestored,
    required super.source,
  });

  factory RehydrateResultModel.fromJson(
    Map<String, dynamic> json, {
    DataSourceType source = DataSourceType.live,
  }) {
    return RehydrateResultModel(
      restoredText: (json['restored_text'] as String?) ?? '',
      tokensRestored: (json['tokens_restored'] as num?)?.toInt() ?? 0,
      source: json['source'] != null
          ? DataSourceType.fromApi(json['source'] as String?)
          : source,
    );
  }
}
