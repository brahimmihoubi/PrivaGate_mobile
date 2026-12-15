import 'package:equatable/equatable.dart';
import 'package:privagate_mobile/features/protection/domain/entities/detected_span.dart';

/// Protection level (PRIVAGATE SRS Section 4.5).
enum ProtectionMode {
  personal('personal', 'Personal'),
  financial('financial', 'Financial'),
  strict('strict', 'Strict');

  final String apiValue;
  final String label;

  const ProtectionMode(this.apiValue, this.label);

  static ProtectionMode fromApi(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'personal':
        return ProtectionMode.personal;
      case 'strict':
        return ProtectionMode.strict;
      case 'financial':
      case 'balanced':
      default:
        return ProtectionMode.financial;
    }
  }
}

/// Origin of the response for the C4 Honesty Rule status badge (SRS Section 3).
enum DataSourceType {
  live('live', 'Live'),
  offline('offline', 'Offline'),
  mockFallback('mock_fallback', 'Demo');

  final String apiValue;
  final String label;

  const DataSourceType(this.apiValue, this.label);

  static DataSourceType fromApi(String? raw) {
    if (raw == 'offline' || raw == 'local') {
      return DataSourceType.offline;
    }
    if (raw == 'mock_fallback' || raw == 'mock') {
      return DataSourceType.mockFallback;
    }
    return DataSourceType.live;
  }
}

/// Digital Verification Certificate issued once Step 4 Re-scan Gate passes
/// (`0 Leaks Remaining`).
class ProtectionCertificate extends Equatable {
  final String certId;
  final String sha256Hash;
  final DateTime issuedAt;
  final String engineVersion;
  final ProtectionMode mode;
  final int leaksRemaining;

  const ProtectionCertificate({
    required this.certId,
    required this.sha256Hash,
    required this.issuedAt,
    required this.engineVersion,
    required this.mode,
    this.leaksRemaining = 0,
  });

  bool get rescanPassed => leaksRemaining == 0;

  @override
  List<Object?> get props => [
        certId,
        sha256Hash,
        issuedAt,
        engineVersion,
        mode,
        leaksRemaining,
      ];
}

/// Result returned by `/api/v1/protect/text` or `/api/v1/protect/file`.
class ProtectionResult extends Equatable {
  final String requestId;
  final DataSourceType source;
  final ProtectionMode mode;
  final String languageDetected;
  final double latencyMs;
  final String vaultToken;
  final String protectedText;
  final String? strictOvermaskedText;
  final List<DetectedSpan> spans;
  final Map<String, int> countsByType;
  final List<String> preservedContext;
  final List<String> overMaskingWarnings;
  final String? sourceFileName;
  final ProtectionCertificate? certificate;

  const ProtectionResult({
    required this.requestId,
    required this.source,
    required this.mode,
    required this.languageDetected,
    required this.latencyMs,
    required this.vaultToken,
    required this.protectedText,
    this.strictOvermaskedText,
    required this.spans,
    required this.countsByType,
    required this.preservedContext,
    required this.overMaskingWarnings,
    this.sourceFileName,
    this.certificate,
  });

  int get totalEntitiesMasked =>
      countsByType.values.fold<int>(0, (sum, count) => sum + count);

  bool get isLive => source == DataSourceType.live;

  double get utilityRetentionPct {
    if (mode == ProtectionMode.strict) return 68.0;
    if (overMaskingWarnings.isNotEmpty) return 76.0;
    return mode == ProtectionMode.financial ? 96.0 : 98.0;
  }

  ProtectionResult copyWith({
    String? sourceFileName,
    ProtectionCertificate? certificate,
  }) {
    return ProtectionResult(
      requestId: requestId,
      source: source,
      mode: mode,
      languageDetected: languageDetected,
      latencyMs: latencyMs,
      vaultToken: vaultToken,
      protectedText: protectedText,
      strictOvermaskedText: strictOvermaskedText,
      spans: spans,
      countsByType: countsByType,
      preservedContext: preservedContext,
      overMaskingWarnings: overMaskingWarnings,
      sourceFileName: sourceFileName ?? this.sourceFileName,
      certificate: certificate ?? this.certificate,
    );
  }

  /// Zero-PII `toString()` so raw protected/sensitive values never appear in logs.
  @override
  String toString() =>
      'ProtectionResult(requestId: $requestId, source: ${source.apiValue}, '
      'mode: ${mode.apiValue}, entities: $totalEntitiesMasked)';

  @override
  List<Object?> get props => [
        requestId,
        source,
        mode,
        languageDetected,
        latencyMs,
        vaultToken,
        protectedText,
        strictOvermaskedText,
        spans,
        countsByType,
        preservedContext,
        overMaskingWarnings,
        sourceFileName,
        certificate,
      ];
}

/// Result returned by `POST /api/v1/vault/rehydrate`.
class RehydrateResult extends Equatable {
  final String restoredText;
  final int tokensRestored;
  final DataSourceType source;

  const RehydrateResult({
    required this.restoredText,
    required this.tokensRestored,
    required this.source,
  });

  @override
  String toString() =>
      'RehydrateResult(tokensRestored: $tokensRestored, source: ${source.apiValue})';

  @override
  List<Object?> get props => [restoredText, tokensRestored, source];
}
