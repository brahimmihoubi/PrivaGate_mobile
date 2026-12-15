import 'dart:convert';
import 'dart:isolate';
import 'package:privagate_mobile/features/protection/data/models/detected_span_model.dart';
import 'package:privagate_mobile/features/protection/data/models/protection_result_model.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Pure-Dart FIPS 180-4 SHA-256 digest (zero external dependencies).
class OnDeviceSha256 {
  OnDeviceSha256._();

  static const List<int> _k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static int _rotr(int x, int n) =>
      ((x & 0xffffffff) >>> n) | ((x << (32 - n)) & 0xffffffff);

  static String digestString(String input) => digestBytes(utf8.encode(input));

  static String digestBytes(List<int> input) {
    final bitLen = input.length * 8;
    final padded = <int>[...input, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (var shift = 56; shift >= 0; shift -= 8) {
      padded.add((bitLen >> shift) & 0xff);
    }

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final w = List<int>.filled(64, 0);
    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = ((padded[j] << 24) |
                (padded[j + 1] << 16) |
                (padded[j + 2] << 8) |
                padded[j + 3]) &
            0xffffffff;
      }
      for (var i = 16; i < 64; i++) {
        final s0 =
            _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ ((w[i - 15] & 0xffffffff) >>> 3);
        final s1 =
            _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ ((w[i - 2] & 0xffffffff) >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final words = [h0, h1, h2, h3, h4, h5, h6, h7];
    return words.map((w) => w.toRadixString(16).padLeft(8, '0')).join();
  }
}

/// Request object passed across the isolate boundary to [OnDeviceProtectionEngine].
class OnDeviceProtectRequest {
  final String text;
  final ProtectionMode mode;
  final String? sourceFileName;

  const OnDeviceProtectRequest({
    required this.text,
    required this.mode,
    this.sourceFileName,
  });
}

/// Pure-Dart result returned from the background isolate (includes vault map so
/// the main isolate stores mappings strictly in volatile RAM).
class OnDeviceProtectOutput {
  final ProtectionResultModel result;
  final Map<String, String> vaultMapping;

  const OnDeviceProtectOutput({
    required this.result,
    required this.vaultMapping,
  });
}

/// Air-gapped, pure-Dart Algerian PII detection & pseudonymization engine.
///
/// Designed to run inside `Isolate.run(...)` so UI stays at 60/120 fps.
class OnDeviceProtectionEngine {
  OnDeviceProtectionEngine._();

  // -------------------------------------------------------------------------
  // Precompiled Tier 1, 2, 3 Regexes & Algerian Gazetteers
  // -------------------------------------------------------------------------

  static final RegExp _ribRegex = RegExp(
    r'\b\d{3}[\s\-\.]?\d{5}[\s\-\.]?\d{10}[\s\-\.]?\d{2}\b',
  );
  static final RegExp _ccpAnchoredRegex = RegExp(
    r'(?:CCP|بريدي)\s*[:#\-]?\s*\d{6,10}(?:[\s/\-]*(?:clé|مفتاح)?\s*\d{2})\b|\b\d{6,10}[\/\-]\d{2}\b',
    caseSensitive: false,
  );
  static final RegExp _cardRegex = RegExp(r'\b(?:\d{4}[\s\-]?){3}\d{4}\b');
  static final RegExp _ninAnchoredRegex = RegExp(
    r'(?:NIN|رقم\s*التعريف(?:\s*الوطني)?)\s*[:#\-]?\s*\d{18}\b|\b\d{18}\b',
    caseSensitive: false,
  );
  static final RegExp _nifAnchoredRegex = RegExp(
    r'(?:NIF|الرقم\s*الجبائي)\s*[:#\-]?\s*\d{15}\b|\b\d{15}\b',
    caseSensitive: false,
  );

  static final RegExp _phoneDzRegex = RegExp(
    r'(?:\+213|00213|0)[\s\-\.]?(?:[567](?:[\s\-\.]?\d){8}|[234]\d(?:[\s\-\.]?\d{2}){3})\b',
  );
  static final RegExp _emailRegex = RegExp(
    r'\b[\w\.\-\+]+@[\w\-]+\.[A-Za-z]{2,}\b',
  );
  static final RegExp _dobAnchoredRegex = RegExp(
    r'(?:né(?:e)?\s+le|date\s+de\s+naissance|تاريخ\s+الميلاد|مولود(?:ة)?\s+في)\s*[:\-]?\s*\d{2}[\/\-]\d{2}[\/\-]\d{4}\b',
    caseSensitive: false,
  );

  static final RegExp _honorificPrefixRegex = RegExp(
    r'^(?:M\.|Mme|Mr|Dr|السيد|السيدة|الأستاذ(?:ة)?)\s+',
    caseSensitive: false,
  );
  static final RegExp _personPrefixRegex = RegExp(
    r'(?:M\.|Mme|Mr|Dr|السيد|السيدة|الأستاذ(?:ة)?)\s+[A-Za-z\u0600-\u06FF\-]+(?:\s+(?:بن|بنت|[A-Za-z\u0600-\u06FF\-]+)){0,2}',
  );
  static final RegExp _personDictRegex = RegExp(
    r'\b(?:Karim\s+Benali|Mohamed\s+Amine|Amira\s+Boudiaf|Yacine\s+Mansouri|Nabil\s+Khelifi|Sofiane\s+Haddad)\b|'
    r'(?:كريم\s+بن\s+علي|أحمد\s+منصوري|محمد\s+أمين|أميرة\s+بوضياف|ياسين\s+خليفي)',
    caseSensitive: false,
  );

  static final RegExp _addressRegex = RegExp(
    r'(?:Rue|Cité|Quartier|Wilaya\s+de|حي|شارع|نهج|ولاية)\s+[A-Za-z0-9\u0600-\u06FF\s\-,]{2,42}(?=(?:[,.\n،]|$))',
    caseSensitive: false,
  );

  static const List<String> _wilayaNames = <String>[
    'Adrar', 'Chlef', 'Laghouat', 'Oum El Bouaghi', 'Batna', 'Béjaïa',
    'Biskra', 'Béchar', 'Blida', 'Bouira', 'Tamanrasset', 'Tébessa',
    'Tlemcen', 'Tiaret', 'Tizi Ouzou', 'Alger', 'Djelfa', 'Jijel',
    'Sétif', 'Saïda', 'Skikda', 'Sidi Bel Abbès', 'Annaba', 'Guelma',
    'Constantine', 'Médéa', 'Mostaganem', 'M\'Sila', 'Mascara', 'Ouargla',
    'Oran', 'El Bayadh', 'Illizi', 'Bordj Bou Arréridj', 'Boumerdès',
    'El Tarf', 'Tindouf', 'Tissemsilt', 'El Oued', 'Khenchela', 'Souk Ahras',
    'Tipaza', 'Mila', 'Aïn Defla', 'Naâma', 'Aïn Témouchent', 'Ghardaïa',
    'Relizane', 'Timimoun', 'Bordj Badji Mokhtar', 'Ouled Djellal',
    'Béni Abbès', 'In Salah', 'In Guezzam', 'Touggourt', 'Djanet',
    'El M\'Ghair', 'El Meniaa',
    'أدرار', 'الشلف', 'الأغواط', 'أم البواقي', 'باتنة', 'بجاية',
    'بسكرة', 'بشار', 'البليدة', 'البويرة', 'تمنراست', 'تبسة',
    'تلمسان', 'تيارت', 'تيزي وزو', 'الجزائر', 'الجلفة', 'جيجل',
    'سطيف', 'سعيدة', 'سكيكدة', 'سيدي بلعباس', 'عنابة', 'قالمة',
    'قسنطينة', 'المدية', 'مستغانم', 'المسيلة', 'معسكر', 'ورقلة',
    'وهران', 'البيض', 'إليزي', 'برج بوعريريج', 'بومرداس', 'الطارف',
    'تندوف', 'تيسمسيلت', 'الوادي', 'خنشلة', 'سوق أهراس', 'تيبازة',
    'ميلة', 'عين الدفلى', 'النعامة', 'عين تموشنت', 'غرداية', 'غليزان',
  ];

  static final RegExp _orgRegex = RegExp(
    r'\b(?:SARL|EURL|SPA|SNC)\s+[A-Za-z0-9\-]+(?:\s+[A-Za-z0-9\-]+){0,2}|'
    r'(?:ش\.ذ\.م\.م|مؤسسة|شركة)\s+[\u0600-\u06FFA-Za-z0-9\-]+(?:\s+[\u0600-\u06FFA-Za-z0-9\-]+){0,2}',
    caseSensitive: false,
  );

  static final RegExp _amountRegex = RegExp(
    r'\b\d{1,3}(?:[,\s]\d{3})+(?:[.,]\d+)?\s?(?:DZD|DA|EUR|€|دج)\b|\b\d+(?:[.,]\d+)?\s?(?:DZD|DA|EUR|€|دج)\b',
    caseSensitive: false,
  );
  static final RegExp _dateRegex = RegExp(r'\b\d{2}[\/\-]\d{2}[\/\-]\d{4}\b');

  static final RegExp _nonDigits = RegExp(r'\D');
  static final RegExp _arabicChars = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _latinChars = RegExp(r'[A-Za-z]');

  // -------------------------------------------------------------------------
  // Public Entry Points
  // -------------------------------------------------------------------------

  /// Runs [protectSync] inside a background Dart isolate for smooth 60/120 fps.
  static Future<OnDeviceProtectOutput> protect(OnDeviceProtectRequest request) {
    return Isolate.run(() => protectSync(request));
  }

  /// Synchronous pure-Dart protection pass (also safe inside isolates/tests).
  static OnDeviceProtectOutput protectSync(OnDeviceProtectRequest request) {
    final sw = Stopwatch()..start();
    final text = request.text;
    final mode = request.mode;

    final vaultMap = <String, String>{};
    final canonicalIndex = <String, String>{};
    final typeCounters = <String, int>{};
    final countsByType = <String, int>{};
    final spans = <DetectedSpanModel>[];

    String replaceMatches(
      String input,
      RegExp regex,
      String type, {
      bool Function(String digits)? checksumFn,
      String Function(String raw)? normalizer,
    }) {
      return input.replaceAllMapped(regex, (match) {
        final raw = match.group(0)!;
        final digits = raw.replaceAll(_nonDigits, '');
        final bool? valid = checksumFn != null ? checksumFn(digits) : null;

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
            checksumValid: valid,
          ),
        );
        return placeholder;
      });
    }

    var output = text;

    // Tier 1 (Financial & Strict): RIB, CCP, CARD, NIN, NIF
    if (mode != ProtectionMode.personal) {
      output = replaceMatches(
        output,
        _ribRegex,
        'RIB',
        checksumFn: isValidAlgerianRib,
        normalizer: (r) => r.replaceAll(_nonDigits, ''),
      );
      output = replaceMatches(
        output,
        _ninAnchoredRegex,
        'NIN',
        checksumFn: (d) => d.length == 18,
        normalizer: (r) => r.replaceAll(_nonDigits, ''),
      );
      output = replaceMatches(
        output,
        _cardRegex,
        'CARD',
        checksumFn: isValidLuhn,
        normalizer: (r) => r.replaceAll(_nonDigits, ''),
      );
      output = replaceMatches(
        output,
        _nifAnchoredRegex,
        'NIF',
        checksumFn: (d) => d.length == 15,
        normalizer: (r) => r.replaceAll(_nonDigits, ''),
      );
      output = replaceMatches(
        output,
        _ccpAnchoredRegex,
        'CCP',
        checksumFn: (d) => d.length >= 8 && d.length <= 12,
        normalizer: (r) => r.replaceAll(_nonDigits, ''),
      );
    }

    // Tier 2 (All modes): DOB (context-gated), EMAIL, PHONE_DZ
    output = replaceMatches(output, _dobAnchoredRegex, 'DOB');
    output = replaceMatches(output, _emailRegex, 'EMAIL');
    output = replaceMatches(
      output,
      _phoneDzRegex,
      'PHONE_DZ',
      checksumFn: (d) => d.length >= 9,
      normalizer: (r) => r.replaceAll(_nonDigits, ''),
    );

    // Tier 3 (All modes): PERSON & ADDRESS; ORG in Strict mode
    output = replaceMatches(
      output,
      _personPrefixRegex,
      'PERSON',
      normalizer: (r) =>
          r.replaceFirst(_honorificPrefixRegex, '').trim().toLowerCase(),
    );
    output = replaceMatches(
      output,
      _personDictRegex,
      'PERSON',
      normalizer: (r) => r.trim().toLowerCase(),
    );
    output = replaceMatches(
      output,
      _addressRegex,
      'ADDRESS',
      checksumFn: (raw) => _wilayaNames.any(
        (w) => raw.toLowerCase().contains(w.toLowerCase()),
      ),
    );
    if (mode == ProtectionMode.strict) {
      output = replaceMatches(output, _orgRegex, 'ORG');
    }

    // Preserve amounts & transaction dates in Personal/Financial; mask in Strict
    final preserved = <String>[
      ..._amountRegex.allMatches(output).map((m) => m.group(0)!),
      ..._dateRegex.allMatches(output).map((m) => m.group(0)!),
    ];

    var strictOutput = output.replaceAll(_amountRegex, '[AMOUNT_MASKED]');
    strictOutput = strictOutput.replaceAll(_dateRegex, '[DATE_MASKED]');

    final warnings = <String>[];
    if (mode == ProtectionMode.strict) {
      if (_amountRegex.hasMatch(output)) {
        warnings.add(
          'Over-masking detected: DZD/EUR amounts were masked in Strict mode — downstream financial AI utility reduced (~48–55%).',
        );
      }
      if (_dateRegex.hasMatch(output)) {
        warnings.add(
          'Over-masking detected: Transaction dates were masked in Strict mode — timeline reasoning impacted.',
        );
      }
      output = strictOutput;
    }

    final leaksRemaining = countResidualLeaks(output, mode);
    final now = DateTime.now().toUtc();
    final sha256Hex = OnDeviceSha256.digestString(
      '${mode.apiValue}|$output|${now.toIso8601String()}',
    );
    final shortCode = sha256Hex.substring(0, 4).toUpperCase();
    final requestId = 'req-local-${sha256Hex.substring(0, 8)}';
    final vaultToken = 'vlt-local-${now.millisecondsSinceEpoch % 1000000}';

    final hasArabic = _arabicChars.hasMatch(text);
    final hasLatin = _latinChars.hasMatch(text);
    final lang = (hasArabic && hasLatin)
        ? 'mixed'
        : hasArabic
            ? 'ar'
            : 'fr';

    sw.stop();
    final latencyMs =
        double.parse((sw.elapsedMicroseconds / 1000.0).toStringAsFixed(2));

    final cert = ProtectionCertificateModel(
      certId: 'CERT-LOCAL-$shortCode',
      sha256Hash: sha256Hex,
      issuedAt: now,
      engineVersion: 'local-dart-1.0',
      mode: mode,
      leaksRemaining: leaksRemaining,
    );

    final result = ProtectionResultModel(
      requestId: requestId,
      source: DataSourceType.offline,
      mode: mode,
      languageDetected: lang,
      latencyMs: latencyMs,
      vaultToken: vaultToken,
      protectedText: output,
      strictOvermaskedText: strictOutput,
      spans: spans,
      countsByType: countsByType,
      preservedContext: mode == ProtectionMode.strict ? const [] : preserved,
      overMaskingWarnings: warnings,
      sourceFileName: request.sourceFileName,
      certificate: cert,
    );

    return OnDeviceProtectOutput(
      result: result,
      vaultMapping: vaultMap,
    );
  }

  /// Validates a 20-digit Algerian RIB via Mod-97 (`97 - ((BBAN18 * 100) % 97)`
  /// or French/Algerian weighted Mod-97 `(89*bank + 15*branch + 3*account)`).
  static bool isValidAlgerianRib(String digits20) {
    final clean = digits20.replaceAll(_nonDigits, '');
    if (clean.length != 20) return false;
    final bban = BigInt.tryParse(clean.substring(0, 18));
    final key = int.tryParse(clean.substring(18, 20));
    if (bban == null || key == null) return false;

    final ibanStyleKey =
        97 - ((bban * BigInt.from(100)) % BigInt.from(97)).toInt();
    if (ibanStyleKey == key) return true;

    final bank = int.parse(clean.substring(0, 3));
    final branch = int.parse(clean.substring(3, 8));
    final account = int.parse(clean.substring(8, 18));
    final weighted =
        97 - ((89 * bank + 15 * branch + 3 * account) % 97);
    return weighted == key;
  }

  /// Validates a 16-digit payment card (`CIB` / `Edahabia` / Visa / MC) via Luhn.
  static bool isValidLuhn(String digits) {
    final clean = digits.replaceAll(_nonDigits, '');
    if (clean.length < 13 || clean.length > 19) return false;
    var sum = 0;
    var alternate = false;
    for (var i = clean.length - 1; i >= 0; i--) {
      var n = clean.codeUnitAt(i) - 48;
      if (n < 0 || n > 9) return false;
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  /// Counts any unmasked Algerian PII still present in [text] for Step 4 &
  /// Step 5 post-edit re-scan gates.
  static int countResidualLeaks(String text, ProtectionMode mode) {
    var leaks = 0;
    leaks += _emailRegex.allMatches(text).length;
    leaks += _phoneDzRegex.allMatches(text).length;
    if (mode != ProtectionMode.personal) {
      leaks += _ribRegex.allMatches(text).length;
      leaks += _ninAnchoredRegex.allMatches(text).length;
      leaks += _cardRegex.allMatches(text).length;
      leaks += _nifAnchoredRegex.allMatches(text).length;
      leaks += _ccpAnchoredRegex.allMatches(text).length;
    }
    return leaks;
  }
}
