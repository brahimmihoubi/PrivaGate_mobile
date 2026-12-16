import 'package:flutter_test/flutter_test.dart';
import 'package:privagate_mobile/core/engine/on_device_image_processor.dart';
import 'package:privagate_mobile/core/engine/on_device_protection_engine.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/entities/synthetic_preset.dart';

void main() {
  group('OnDeviceSha256', () {
    test('matches standard FIPS 180-4 SHA-256 test vector for "abc"', () {
      expect(
        OnDeviceSha256.digestString('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });
  });

  group('OnDeviceProtectionEngine', () {
    test('validates Mod-97 RIB and Luhn card checksums', () {
      expect(
        OnDeviceProtectionEngine.isValidAlgerianRib('00799999001234567828'),
        isTrue,
      );
      expect(
        OnDeviceProtectionEngine.isValidAlgerianRib('00799999001234567899'),
        isFalse,
      );
      expect(OnDeviceProtectionEngine.isValidLuhn('4532015112830366'), isTrue);
      expect(OnDeviceProtectionEngine.isValidLuhn('4532015112830367'), isFalse);
    });

    test('maintains canonical consistency across repeated normalized RIBs', () {
      const text =
          'Virement de M. Karim Benali (RIB 007 99999 0012345678 28, tél 0551 23 45 67) '
          'vers le compte 00799999001234567828.';
      final out = OnDeviceProtectionEngine.protectSync(
        const OnDeviceProtectRequest(
          text: text,
          mode: ProtectionMode.financial,
        ),
      );

      expect(out.result.source, DataSourceType.offline);
      expect(out.result.countsByType['RIB'], 2);
      expect(out.result.countsByType['PERSON'], 1);
      expect(out.result.countsByType['PHONE_DZ'], 1);
      expect(
        RegExp(r'\[RIB_001\]').allMatches(out.result.protectedText).length,
        2,
      );
      expect(out.result.certificate?.certId, startsWith('CERT-LOCAL-'));
      expect(out.result.certificate?.leaksRemaining, 0);
      expect(out.result.c4Metrics?.leakagePassed, isTrue);
      expect(out.result.c4Metrics?.precision, 100);
    });

    test('enforces Personal vs Financial vs Strict levels properly', () {
      const sample =
          'السيد كريم بن علي (RIB: 007 99999 0012345678 28) حول مبلغ 450,000 دج بتاريخ 12/12/2026.';

      final personal = OnDeviceProtectionEngine.protectSync(
        const OnDeviceProtectRequest(
          text: sample,
          mode: ProtectionMode.personal,
        ),
      );
      expect(personal.result.protectedText, contains('[PERSON_001]'));
      expect(personal.result.protectedText, contains('007 99999 0012345678 28'));
      expect(personal.result.protectedText, contains('450,000 دج'));

      final financial = OnDeviceProtectionEngine.protectSync(
        const OnDeviceProtectRequest(
          text: sample,
          mode: ProtectionMode.financial,
        ),
      );
      expect(financial.result.protectedText, contains('[RIB_001]'));
      expect(financial.result.protectedText, contains('450,000 دج'));
      expect(financial.result.overMaskingWarnings, isEmpty);

      final strict = OnDeviceProtectionEngine.protectSync(
        const OnDeviceProtectRequest(
          text: sample,
          mode: ProtectionMode.strict,
        ),
      );
      expect(strict.result.protectedText, contains('[AMOUNT_MASKED]'));
      expect(strict.result.protectedText, contains('[DATE_MASKED]'));
      expect(strict.result.overMaskingWarnings, isNotEmpty);
    });

    test('detects web Algerian banking sample and computes C4 metrics', () {
      final webSample = SyntheticPreset.presets
          .firstWhere((preset) => preset.id == 'web_dz_banking');
      final out = OnDeviceProtectionEngine.protectSync(
        OnDeviceProtectRequest(
          text: webSample.text,
          mode: ProtectionMode.financial,
        ),
      );

      expect(out.result.protectedText, contains('[EMAIL_001]'));
      expect(out.result.protectedText, contains('[PHONE_DZ_001]'));
      expect(out.result.protectedText, contains('[RIB_001]'));
      expect(out.result.protectedText, contains('[NIF_001]'));
      expect(out.result.protectedText, contains('[NIN_001]'));
      expect(out.result.c4Metrics, isNotNull);
      expect(out.result.c4Metrics!.leakagePassed, isTrue);
    });
  });

  group('OnDeviceImageProcessor', () {
    test('normalizes text to PNG and runs luminance + inverted threshold pass',
        () async {
      final png = await OnDeviceImageProcessor.renderTextToPng(
        'Titulaire : Amel Kaci\nRIB : 0079999900000123456789',
        width: 240,
        height: 180,
      );
      expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

      final phases = <String>[];
      final processed = await OnDeviceImageProcessor.preparePngForOcr(
        png,
        adjustments: const ImagePrepAdjustments(
          rotation: 90,
          contrast: 115,
          brightness: 5,
          grayscale: true,
        ),
        onProgress: (phase, _) => phases.add(phase),
      );

      expect(phases, containsAll(<String>['luminance', 'threshold']));
      expect(processed.width, 180);
      expect(processed.height, 240);
      expect(processed.initialPng.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(processed.thresholdPng.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    });
  });

  group('ProtectionLocalEngineDataSource Volatile RAM Vault', () {
    test('rehydrates protected text and purges mappings cleanly', () async {
      final ds = ProtectionLocalEngineDataSource();
      addTearDown(ds.purgeAll);

      final result = await ds.protectText(
        text: 'Client M. Karim Benali phone 0551 23 45 67',
        mode: ProtectionMode.financial,
      );
      expect(ds.activeVaultCount, 1);

      final restored = await ds.rehydrate(
        vaultToken: result.vaultToken,
        protectedText: result.protectedText,
      );
      expect(restored.restoredText, contains('0551 23 45 67'));
      expect(restored.source, DataSourceType.offline);

      await ds.purgeVault(vaultToken: result.vaultToken);
      expect(ds.activeVaultCount, 0);
      await expectLater(
        ds.rehydrate(
          vaultToken: result.vaultToken,
          protectedText: result.protectedText,
        ),
        throwsException,
      );
    });
  });
}
