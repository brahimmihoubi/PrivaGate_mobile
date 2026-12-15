import 'dart:async';
import 'dart:io';

import 'package:privagate_mobile/core/engine/on_device_protection_engine.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/features/protection/data/models/protection_result_model.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

class _LocalVaultEntry {
  final Map<String, String> mapping;
  final Timer ttlTimer;

  _LocalVaultEntry({required this.mapping, required this.ttlTimer});
}

/// On-device air-gapped DataSource wrapping [OnDeviceProtectionEngine] and a
/// strictly volatile RAM vault (`15m` TTL, zero disk persistence).
class ProtectionLocalEngineDataSource {
  static const Duration defaultTtl = Duration(minutes: 15);

  /// Volatile RAM-only store: never serialized to SharedPreferences, SQLite,
  /// or temporary files.
  final Map<String, _LocalVaultEntry> _volatileVault = {};

  Future<ProtectionResultModel> protectText({
    required String text,
    required ProtectionMode mode,
    String? sourceFileName,
  }) async {
    final output = await OnDeviceProtectionEngine.protect(
      OnDeviceProtectRequest(
        text: text,
        mode: mode,
        sourceFileName: sourceFileName,
      ),
    );
    _storeVault(output.result.vaultToken, output.vaultMapping);
    return output.result;
  }

  /// Processes plain-text files (`.txt`, `.csv`) locally on-device; returns a
  /// clear error for binary `.pdf` / `.docx` that require backend OCR/parsing.
  Future<ProtectionResultModel> protectFile({
    required String filePath,
    required String fileName,
    required ProtectionMode mode,
  }) async {
    final lower = fileName.toLowerCase();
    final isPlainText = lower.endsWith('.txt') || lower.endsWith('.csv');
    if (!isPlainText) {
      throw const ServerException(
        'Offline OCR/PDF extraction requires backend connection or on-device ML plugin; Text and TXT/CSV modes are 100% active offline.',
        statusCode: 422,
      );
    }

    final file = File(filePath);
    if (!await file.exists()) {
      throw const ServerException(
        'Selected local file could not be read from temporary storage.',
        statusCode: 404,
      );
    }

    final contents = await file.readAsString();
    return protectText(
      text: contents,
      mode: mode,
      sourceFileName: fileName,
    );
  }

  /// Registers a user-selected manual mask from Step 5 (`[CUSTOM_N]`) into the
  /// active RAM vault so Rehydrate restores it seamlessly.
  String registerCustomMask({
    required String vaultToken,
    required String originalText,
  }) {
    final existing = _volatileVault[vaultToken]?.mapping ?? <String, String>{};
    var nextIdx = 1;
    while (existing.containsKey('[CUSTOM_$nextIdx]')) {
      nextIdx++;
    }
    final placeholder = '[CUSTOM_$nextIdx]';
    final updated = Map<String, String>.from(existing)
      ..[placeholder] = originalText;
    _storeVault(vaultToken, updated);
    return placeholder;
  }

  Future<RehydrateResultModel> rehydrate({
    required String vaultToken,
    required String protectedText,
  }) async {
    final entry = _volatileVault[vaultToken];
    if (entry == null) {
      throw const ServerException(
        'Local vault token expired or already purged from RAM.',
        statusCode: 404,
      );
    }

    var restored = protectedText;
    var count = 0;
    for (final kv in entry.mapping.entries) {
      if (restored.contains(kv.key)) {
        restored = restored.replaceAll(kv.key, kv.value);
        count++;
      }
    }

    return RehydrateResultModel(
      restoredText: restored,
      tokensRestored: count,
      source: DataSourceType.offline,
    );
  }

  Future<bool> purgeVault({required String vaultToken}) async {
    final removed = _volatileVault.remove(vaultToken);
    removed?.ttlTimer.cancel();
    return true;
  }

  /// Immediately destroys every local RAM vault entry (called on Sign Out and
  /// `AppLifecycleState.detached`).
  void purgeAll() {
    for (final entry in _volatileVault.values) {
      entry.ttlTimer.cancel();
    }
    _volatileVault.clear();
  }

  int get activeVaultCount => _volatileVault.length;

  void _storeVault(String token, Map<String, String> mapping) {
    _volatileVault[token]?.ttlTimer.cancel();
    final timer = Timer(defaultTtl, () {
      _volatileVault.remove(token);
    });
    _volatileVault[token] = _LocalVaultEntry(
      mapping: mapping,
      ttlTimer: timer,
    );
  }
}
