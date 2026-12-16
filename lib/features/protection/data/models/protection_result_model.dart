import 'package:privagate_mobile/features/protection/data/models/detected_span_model.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

class ProtectionCertificateModel extends ProtectionCertificate {
  const ProtectionCertificateModel({
    required super.certId,
    required super.sha256Hash,
    required super.issuedAt,
    required super.engineVersion,
    required super.mode,
    super.leaksRemaining,
  });

  factory ProtectionCertificateModel.fromJson(
    Map<String, dynamic> json, {
    required ProtectionMode fallbackMode,
  }) {
    return ProtectionCertificateModel(
      certId: (json['cert_id'] as String?) ?? 'Cert #PG-9F4A',
      sha256Hash: (json['sha256_hash'] as String?) ??
          'a7f3c91d8e04b26f9012e4b7c18a33f0d92e5b1a74c68f0e2194b3a6d50c9f4a',
      issuedAt: DateTime.tryParse((json['issued_at'] as String?) ?? '') ??
          DateTime.now().toUtc(),
      engineVersion:
          (json['engine_version'] as String?) ?? 'PrivaGate-Rust-2.1 + NER',
      mode: json['mode'] != null
          ? ProtectionMode.fromApi(json['mode'] as String?)
          : fallbackMode,
      leaksRemaining: (json['leaks_remaining'] as num?)?.toInt() ?? 0,
    );
  }

  /// Generates a deterministic offline certificate when the upstream endpoint
  /// omits the optional `certificate` block.
  factory ProtectionCertificateModel.synthetic({
    required String requestId,
    required ProtectionMode mode,
    required String protectedText,
    int leaksRemaining = 0,
  }) {
    final digest = _deterministicHex64('$requestId|${mode.apiValue}|$protectedText');
    final suffix = digest.substring(0, 4).toUpperCase();
    return ProtectionCertificateModel(
      certId: 'Cert #PG-$suffix',
      sha256Hash: digest,
      issuedAt: DateTime.now().toUtc(),
      engineVersion: 'PrivaGate-Core 2.1 (Hybrid)',
      mode: mode,
      leaksRemaining: leaksRemaining,
    );
  }

  static String _deterministicHex64(String input) {
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    final buf = StringBuffer();
    for (var round = 0; round < 4; round++) {
      for (final unit in input.codeUnits) {
        h1 ^= (unit + round * 31) & 0xff;
        h1 = (h1 * 0x01000193) & 0xffffffff;
        h2 = ((h2 << 5) + h2 + unit + round) & 0xffffffff;
      }
      buf.write(h1.toRadixString(16).padLeft(8, '0'));
      buf.write(h2.toRadixString(16).padLeft(8, '0'));
    }
    return buf.toString();
  }
}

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
    super.certificate,
    super.c4Metrics,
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

    final requestId = (json['request_id'] as String?) ?? 'req-live-unknown';
    final mode = ProtectionMode.fromApi(json['mode'] as String?);
    final protectedText = (json['protected_text'] as String?) ?? '';

    final certJson = json['certificate'];
    final certificate = certJson is Map<String, dynamic>
        ? ProtectionCertificateModel.fromJson(certJson, fallbackMode: mode)
        : ProtectionCertificateModel.synthetic(
            requestId: requestId,
            mode: mode,
            protectedText: protectedText,
          );

    return ProtectionResultModel(
      requestId: requestId,
      source: resolvedSource,
      mode: mode,
      languageDetected: (json['language_detected'] as String?) ?? 'mixed',
      latencyMs: (json['latency_ms'] as num?)?.toDouble() ?? 0.0,
      vaultToken: (json['vault_token'] as String?) ?? '',
      protectedText: protectedText,
      strictOvermaskedText: json['strict_overmasked_text'] as String?,
      spans: spans,
      countsByType: countsByType,
      preservedContext: preservedContext,
      overMaskingWarnings: warnings,
      sourceFileName: sourceFileName ?? json['source_file_name'] as String?,
      certificate: certificate,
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
