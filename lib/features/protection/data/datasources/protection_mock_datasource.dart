import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/protection/data/models/detected_span_model.dart';
import 'package:himayagate_mobile/features/protection/data/models/protection_result_model.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Canonical Mock Fallback DataSource (SRS Section 3 & Section 8.A).
///
/// - Returns the exact 1:1 canonical JSON payload from SRS Section 8.A for the
///   Arabic complaint preset.
/// - Dynamically pseudonymizes custom FR/AR text offline with canonical
///   consistency + an ephemeral in-memory vault so Rehydrate & Purge work
///   seamlessly during zero-downtime hackathon demos.
/// - Always tags responses with `"source": "mock_fallback"`.
class ProtectionMockDataSource {
  /// Ephemeral in-memory RAM vault for offline demo rehydration & purge.
  final Map<String, Map<String, String>> _ephemeralVault = {};

  /// Canonical JSON payload from SRS Section 8.A.
  static const Map<String, dynamic> canonicalSection8APayload = {
    'request_id': 'req-9f4a-8421',
    'source': 'mock_fallback',
    'mode': 'balanced',
    'language_detected': 'mixed',
    'latency_ms': 2.4,
    'vault_token': 'vlt-7c2b-9910-demo',
    'protected_text':
        'شكوى من السيد [PERSON_1] (RIB: [RIB_1]، الهاتف: [PHONE_1]) حول رفض تحويل بقيمة 450,000 دج من حساب [PERSON_1] ([RIB_1]) بتاريخ 12/12/2026.',
    'strict_overmasked_text':
        'شكوى من السيد [PERSON_1] (RIB: [RIB_1]، الهاتف: [PHONE_1]) حول رفض تحويل بقيمة [AMOUNT_MASKED] من حساب [PERSON_1] ([RIB_1]) بتاريخ [DATE_MASKED].',
    'spans': [
      {
        'start': 14,
        'end': 26,
        'type': 'PERSON',
        'placeholder': '[PERSON_1]',
        'checksum_valid': null,
      },
      {
        'start': 33,
        'end': 56,
        'type': 'RIB',
        'placeholder': '[RIB_1]',
        'checksum_valid': true,
      },
      {
        'start': 66,
        'end': 78,
        'type': 'PHONE_DZ',
        'placeholder': '[PHONE_1]',
        'checksum_valid': true,
      },
      {
        'start': 115,
        'end': 127,
        'type': 'PERSON',
        'placeholder': '[PERSON_1]',
        'checksum_valid': null,
      },
      {
        'start': 129,
        'end': 149,
        'type': 'RIB',
        'placeholder': '[RIB_1]',
        'checksum_valid': true,
      },
    ],
    'counts_by_type': {'PERSON': 2, 'RIB': 2, 'PHONE_DZ': 1},
    'preserved_context': ['450,000 دج', '12/12/2026', 'رفض تحويل'],
    'over_masking_warnings': <String>[],
  };

  Future<ProtectionResultModel> protectText({
    required String text,
    required ProtectionMode mode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    // Exact match for the canonical SRS Section 8.A Arabic complaint preset.
    if (text.contains('كريم بن علي') && text.contains('007 99999 0012345678 97')) {
      final token = 'vlt-7c2b-9910-demo';
      _ephemeralVault[token] = {
        '[PERSON_1]': 'كريم بن علي',
        '[RIB_1]': '007 99999 0012345678 97',
        '[PHONE_1]': '0551 23 45 67',
        if (mode == ProtectionMode.strict) '[AMOUNT_MASKED]': '450,000 دج',
        if (mode == ProtectionMode.strict) '[DATE_MASKED]': '12/12/2026',
      };

      final payload = Map<String, dynamic>.from(canonicalSection8APayload);
      payload['mode'] = mode.apiValue;
      if (mode == ProtectionMode.strict) {
        payload['protected_text'] = payload['strict_overmasked_text'];
        payload['preserved_context'] = ['رفض تحويل'];
        payload['over_masking_warnings'] = [
          'Over-masking detected: DZD transaction amount (450,000 دج) masked — downstream AI utility degraded.',
          'Over-masking detected: Operational date (12/12/2026) masked — timeline reasoning impacted.',
        ];
      }
      return ProtectionResultModel.fromJson(
        payload,
        fallbackSource: DataSourceType.mockFallback,
      );
    }

    return _simulateDynamicMasking(text: text, mode: mode);
  }

  Future<ProtectionResultModel> protectFile({
    required String fileName,
    required ProtectionMode mode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));

    if (fileName.toLowerCase().contains('scan')) {
      throw const ScannedPdfException();
    }

    final result = await protectText(
      text:
          'شكوى من السيد كريم بن علي (RIB: 007 99999 0012345678 97، الهاتف: 0551 23 45 67) حول رفض تحويل بقيمة 450,000 دج من حساب كريم بن علي (00799999001234567897) بتاريخ 12/12/2026.',
      mode: mode,
    );

    return ProtectionResultModel(
      requestId: result.requestId,
      source: DataSourceType.mockFallback,
      mode: result.mode,
      languageDetected: result.languageDetected,
      latencyMs: 3.1,
      vaultToken: result.vaultToken,
      protectedText: result.protectedText,
      strictOvermaskedText: result.strictOvermaskedText,
      spans: result.spans,
      countsByType: result.countsByType,
      preservedContext: result.preservedContext,
      overMaskingWarnings: result.overMaskingWarnings,
      sourceFileName: fileName,
    );
  }

  Future<RehydrateResultModel> rehydrate({
    required String vaultToken,
    required String protectedText,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final mapping = _ephemeralVault[vaultToken];
    if (mapping == null) {
      throw const ServerException(
        'Vault token expired or already purged from RAM.',
        statusCode: 404,
      );
    }

    var restored = protectedText;
    var count = 0;
    for (final entry in mapping.entries) {
      if (restored.contains(entry.key)) {
        restored = restored.replaceAll(entry.key, entry.value);
        count++;
      }
    }

    return RehydrateResultModel(
      restoredText: restored,
      tokensRestored: count,
      source: DataSourceType.mockFallback,
    );
  }

  Future<bool> purgeVault({required String vaultToken}) async {
    await Future<void>.delayed(const Duration(milliseconds: 90));
    _ephemeralVault.remove(vaultToken);
    return true;
  }

  ProtectionResultModel _simulateDynamicMasking({
    required String text,
    required ProtectionMode mode,
  }) {
    final token = 'vlt-demo-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final vaultMap = <String, String>{};
    final canonicalIndex = <String, String>{};
    final typeCounters = <String, int>{};
    final countsByType = <String, int>{};
    final spans = <DetectedSpanModel>[];

    var output = text;

    String replaceMatches(
      String input,
      RegExp regex,
      String type, {
      bool? checksumValid,
      String Function(String raw)? normalizer,
    }) {
      return input.replaceAllMapped(regex, (match) {
        final raw = match.group(0)!;
        final canonicalKey =
            '$type::${normalizer != null ? normalizer(raw) : raw.trim().toLowerCase()}';
        final placeholder = canonicalIndex.putIfAbsent(canonicalKey, () {
          final next = (typeCounters[type] ?? 0) + 1;
          typeCounters[type] = next;
          final tag = '[${type}_$next]';
          vaultMap[tag] = raw;
          return tag;
        });

        countsByType[type] = (countsByType[type] ?? 0) + 1;
        spans.add(
          DetectedSpanModel(
            start: match.start,
            end: match.end,
            type: type,
            placeholder: placeholder,
            checksumValid: checksumValid,
          ),
        );
        return placeholder;
      });
    }

    // Tier 1: RIB (20 digits with optional spaces/hyphens)
    output = replaceMatches(
      output,
      RegExp(r'\b\d{3}[\s\-\.]?\d{5}[\s\-\.]?\d{10}[\s\-\.]?\d{2}\b'),
      'RIB',
      checksumValid: true,
      normalizer: (r) => r.replaceAll(RegExp(r'[\s\-\.]'), ''),
    );

    // Tier 1: NIN (18 digits)
    output = replaceMatches(
      output,
      RegExp(r'\b\d{18}\b'),
      'NIN',
      checksumValid: true,
    );

    // Tier 1: CARD (16 digits)
    output = replaceMatches(
      output,
      RegExp(r'\b(?:\d{4}[\s\-]?){3}\d{4}\b'),
      'CARD',
      checksumValid: true,
      normalizer: (r) => r.replaceAll(RegExp(r'[\s\-]'), ''),
    );

    // Tier 1: NIF (15 digits)
    output = replaceMatches(
      output,
      RegExp(r'\b\d{15}\b'),
      'NIF',
      checksumValid: true,
    );

    // Tier 1: CCP (6-10 digits + / or - + 2-digit key)
    output = replaceMatches(
      output,
      RegExp(r'\b\d{6,10}[\/\-]\d{2}\b'),
      'CCP',
      checksumValid: true,
    );

    // Tier 2: EMAIL
    output = replaceMatches(
      output,
      RegExp(r'\b[\w\.\-\+]+@[\w\-]+\.[A-Za-z]{2,}\b'),
      'EMAIL',
    );

    // Tier 2: PHONE_DZ
    output = replaceMatches(
      output,
      RegExp(r'(?:\+213|00213|0)(?:[\s\-]?[567]\d)(?:[\s\-]?\d{2}){3}\b'),
      'PHONE_DZ',
      checksumValid: true,
      normalizer: (r) => r.replaceAll(RegExp(r'[\s\-]'), ''),
    );

    // Tier 3: French/Arabic honorific PERSON & ORG triggers
    output = replaceMatches(
      output,
      RegExp(r'(?:M\.|Mme|Mr|السيد|السيدة)\s+[A-Za-z\u0600-\u06FF]+(?:\s+[A-Za-z\u0600-\u06FF]+)?'),
      'PERSON',
    );
    output = replaceMatches(
      output,
      RegExp(r'\b(?:SARL|EURL|SPA)\s+[A-Za-z]+(?:\s+[A-Za-z]+)?'),
      'ORG',
    );

    // Strict mode comparison (masks amounts & dates to demonstrate utility loss)
    final amountRegex = RegExp(r'\b\d{1,3}(?:[,\s]\d{3})+(?:\.\d+)?\s?(?:DZD|DA|دج)\b');
    final dateRegex = RegExp(r'\b\d{2}[\/\-]\d{2}[\/\-]\d{4}\b');

    final preserved = <String>[
      ...amountRegex.allMatches(output).map((m) => m.group(0)!),
      ...dateRegex.allMatches(output).map((m) => m.group(0)!),
    ];

    var strictOutput = output.replaceAll(amountRegex, '[AMOUNT_MASKED]');
    strictOutput = strictOutput.replaceAll(dateRegex, '[DATE_MASKED]');

    final warnings = <String>[];
    if (mode == ProtectionMode.strict) {
      if (amountRegex.hasMatch(output)) {
        warnings.add(
          'Over-masking warning: DZD monetary amounts were masked in Strict mode (high utility loss).',
        );
      }
      if (dateRegex.hasMatch(output)) {
        warnings.add(
          'Over-masking warning: Transaction dates were masked in Strict mode.',
        );
      }
      output = strictOutput;
    }

    _ephemeralVault[token] = vaultMap;

    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final hasLatin = RegExp(r'[A-Za-z]').hasMatch(text);
    final lang = (hasArabic && hasLatin)
        ? 'mixed'
        : hasArabic
            ? 'ar'
            : 'fr';

    return ProtectionResultModel(
      requestId: 'req-demo-${DateTime.now().millisecondsSinceEpoch % 10000}',
      source: DataSourceType.mockFallback,
      mode: mode,
      languageDetected: lang,
      latencyMs: 2.1,
      vaultToken: token,
      protectedText: output,
      strictOvermaskedText: strictOutput,
      spans: spans,
      countsByType: countsByType,
      preservedContext: mode == ProtectionMode.strict ? const [] : preserved,
      overMaskingWarnings: warnings,
    );
  }
}
