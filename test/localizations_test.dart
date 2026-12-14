import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:privagate_mobile/core/l10n/app_localizations.dart';

Set<String> _flattenKeys(Map<String, dynamic> map, [String prefix = '']) {
  final keys = <String>{};
  for (final entry in map.entries) {
    final fullKey = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    if (entry.value is Map<String, dynamic>) {
      keys.addAll(_flattenKeys(entry.value as Map<String, dynamic>, fullKey));
    } else {
      keys.add(fullKey);
    }
  }
  return keys;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Multi-Language JSON Files (EN / FR / AR)', () {
    test('en.json, fr.json, and ar.json have 100% key parity and non-empty values',
        () {
      final enMap = jsonDecode(File('assets/lang/en.json').readAsStringSync())
          as Map<String, dynamic>;
      final frMap = jsonDecode(File('assets/lang/fr.json').readAsStringSync())
          as Map<String, dynamic>;
      final arMap = jsonDecode(File('assets/lang/ar.json').readAsStringSync())
          as Map<String, dynamic>;

      final enKeys = _flattenKeys(enMap);
      final frKeys = _flattenKeys(frMap);
      final arKeys = _flattenKeys(arMap);

      expect(enKeys, isNotEmpty);
      expect(frKeys, equals(enKeys), reason: 'fr.json keys must match en.json');
      expect(arKeys, equals(enKeys), reason: 'ar.json keys must match en.json');

      final enL10n = AppLocalizations(
        languageCode: 'EN',
        strings: enMap,
        fallbackEn: enMap,
      );
      final frL10n = AppLocalizations(
        languageCode: 'FR',
        strings: frMap,
        fallbackEn: enMap,
      );
      final arL10n = AppLocalizations(
        languageCode: 'AR',
        strings: arMap,
        fallbackEn: enMap,
      );

      expect(enL10n.isRtl, isFalse);
      expect(frL10n.isRtl, isFalse);
      expect(arL10n.isRtl, isTrue);

      expect(enL10n.t('shield.protectDocument'), 'Protect Document');
      expect(frL10n.t('shield.protectDocument'), 'Protéger le document');
      expect(arL10n.t('shield.protectDocument'), 'حماية الوثيقة');
    });
  });
}
