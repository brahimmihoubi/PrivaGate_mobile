import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/detected_span.dart';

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
  live('live', 'Live Engine'),
  mockFallback('mock_fallback', 'Simulated Demo Data');

  final String apiValue;
  final String label;

  const DataSourceType(this.apiValue, this.label);

  static DataSourceType fromApi(String? raw) {
    if (raw == 'mock_fallback' || raw == 'mock') {
      return DataSourceType.mockFallback;
    }
    return DataSourceType.live;
  }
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
  });

  int get totalEntitiesMasked =>
      countsByType.values.fold<int>(0, (sum, count) => sum + count);

  bool get isLive => source == DataSourceType.live;

  ProtectionResult copyWith({
    String? sourceFileName,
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
    );
  }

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
  List<Object?> get props => [restoredText, tokensRestored, source];
}
