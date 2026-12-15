import 'package:equatable/equatable.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/entities/vault_session.dart';

enum ProtectionStatus {
  initial,
  loading,
  success,
  failure,
}

class ProtectionState extends Equatable {
  final ProtectionStatus status;
  final ProtectionMode mode;
  final ProtectionResult? result;
  final String? lastOriginalText;
  final RehydrateResult? rehydrateResult;
  final List<VaultSession> activeVaults;
  final bool isVaultBusy;
  final bool vaultPurged;
  final bool showStrictPreview;
  final String? errorMessage;
  final String? errorCode;
  final String? infoBanner;

  const ProtectionState({
    this.status = ProtectionStatus.initial,
    this.mode = ProtectionMode.financial,
    this.result,
    this.lastOriginalText,
    this.rehydrateResult,
    this.activeVaults = const [],
    this.isVaultBusy = false,
    this.vaultPurged = false,
    this.showStrictPreview = false,
    this.errorMessage,
    this.errorCode,
    this.infoBanner,
  });

  ProtectionState copyWith({
    ProtectionStatus? status,
    ProtectionMode? mode,
    ProtectionResult? result,
    bool clearResult = false,
    String? lastOriginalText,
    bool clearOriginalText = false,
    RehydrateResult? rehydrateResult,
    bool clearRehydrate = false,
    List<VaultSession>? activeVaults,
    bool? isVaultBusy,
    bool? vaultPurged,
    bool? showStrictPreview,
    String? errorMessage,
    bool clearError = false,
    String? errorCode,
    String? infoBanner,
    bool clearInfoBanner = false,
  }) {
    return ProtectionState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      result: clearResult ? null : (result ?? this.result),
      lastOriginalText: clearOriginalText
          ? null
          : (lastOriginalText ?? this.lastOriginalText),
      rehydrateResult:
          clearRehydrate ? null : (rehydrateResult ?? this.rehydrateResult),
      activeVaults: activeVaults ?? this.activeVaults,
      isVaultBusy: isVaultBusy ?? this.isVaultBusy,
      vaultPurged: vaultPurged ?? this.vaultPurged,
      showStrictPreview: showStrictPreview ?? this.showStrictPreview,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      infoBanner: clearInfoBanner ? null : (infoBanner ?? this.infoBanner),
    );
  }

  @override
  String toString() =>
      'ProtectionState(status: $status, mode: ${mode.apiValue}, '
      'vaults: ${activeVaults.length}, purged: $vaultPurged)';

  @override
  List<Object?> get props => [
        status,
        mode,
        result,
        lastOriginalText,
        rehydrateResult,
        activeVaults,
        isVaultBusy,
        vaultPurged,
        showStrictPreview,
        errorMessage,
        errorCode,
        infoBanner,
      ];
}
