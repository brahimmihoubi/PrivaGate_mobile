import 'dart:convert';
import 'package:flutter/services.dart';

/// Lightweight JSON-backed multi-language loader for PRIVAGATE (`EN`, `FR`, `AR`).
///
/// Loads `assets/lang/en.json`, `assets/lang/fr.json`, or `assets/lang/ar.json`
/// and resolves nested dot-notation keys such as `t('shield.protectDocument')`.
class AppLocalizations {
  static const List<String> supportedCodes = ['EN', 'FR', 'AR'];

  final String languageCode;
  final Map<String, dynamic> _strings;
  final Map<String, dynamic> _fallbackEn;

  const AppLocalizations({
    required this.languageCode,
    required Map<String, dynamic> strings,
    required Map<String, dynamic> fallbackEn,
  })  : _strings = strings,
        _fallbackEn = fallbackEn;

  bool get isRtl => languageCode.toUpperCase() == 'AR';

  static String assetPathFor(String code) {
    final normalized = code.toLowerCase();
    if (normalized == 'fr') return 'assets/lang/fr.json';
    if (normalized == 'ar') return 'assets/lang/ar.json';
    return 'assets/lang/en.json';
  }

  /// Loads the requested language JSON alongside English fallback from assets.
  static Future<AppLocalizations> load(
    String languageCode, {
    AssetBundle? bundle,
  }) async {
    final activeBundle = bundle ?? rootBundle;
    final enRaw = await activeBundle.loadString('assets/lang/en.json');
    final enMap = jsonDecode(enRaw) as Map<String, dynamic>;

    final upper = languageCode.toUpperCase();
    if (upper == 'EN') {
      return AppLocalizations(
        languageCode: 'EN',
        strings: enMap,
        fallbackEn: enMap,
      );
    }

    final targetRaw = await activeBundle.loadString(assetPathFor(upper));
    final targetMap = jsonDecode(targetRaw) as Map<String, dynamic>;
    return AppLocalizations(
      languageCode: upper,
      strings: targetMap,
      fallbackEn: enMap,
    );
  }

  /// Resolves a dot-separated key (e.g. `drawer.signOut`), falling back to
  /// English if missing, or returning [key] itself if undefined.
  String t(String key) {
    return _lookup(_strings, key) ?? _lookup(_fallbackEn, key) ?? key;
  }

  static String? _lookup(Map<String, dynamic> map, String dotKey) {
    dynamic current = map;
    for (final segment in dotKey.split('.')) {
      if (current is Map<String, dynamic> && current.containsKey(segment)) {
        current = current[segment];
      } else {
        return null;
      }
    }
    return current is String ? current : null;
  }
}
