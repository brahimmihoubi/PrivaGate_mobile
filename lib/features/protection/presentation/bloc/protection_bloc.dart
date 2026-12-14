import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/vault_session.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/protect_file_usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/protect_text_usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/vault_usecases.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_state.dart';

class ProtectionBloc extends Bloc<ProtectionEvent, ProtectionState> {
  static const Duration defaultVaultTtl = Duration(minutes: 15);

  final ProtectTextUseCase protectTextUseCase;
  final ProtectFileUseCase protectFileUseCase;
  final RehydrateVaultUseCase rehydrateVaultUseCase;
  final PurgeVaultUseCase purgeVaultUseCase;

  ProtectionBloc({
    required this.protectTextUseCase,
    required this.protectFileUseCase,
    required this.rehydrateVaultUseCase,
    required this.purgeVaultUseCase,
  }) : super(const ProtectionState()) {
    on<ProtectionModeChanged>(_onModeChanged);
    on<ProtectionTextSubmitted>(_onTextSubmitted);
    on<ProtectionFileSubmitted>(_onFileSubmitted);
    on<ProtectionRehydrateRequested>(_onRehydrateRequested);
    on<ProtectionPurgeVaultRequested>(_onPurgeVaultRequested);
    on<ProtectionPurgeSpecificVaultRequested>(_onPurgeSpecificVaultRequested);
    on<ProtectionPurgeAllVaultsRequested>(_onPurgeAllVaultsRequested);
    on<ProtectionStrictPreviewToggled>(_onStrictPreviewToggled);
    on<ProtectionResetRequested>(_onResetRequested);
  }

  void _onModeChanged(
    ProtectionModeChanged event,
    Emitter<ProtectionState> emit,
  ) {
    emit(state.copyWith(mode: event.mode, clearError: true));
  }

  Future<void> _onTextSubmitted(
    ProtectionTextSubmitted event,
    Emitter<ProtectionState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProtectionStatus.loading,
        lastOriginalText: event.text,
        clearError: true,
        clearRehydrate: true,
        clearInfoBanner: true,
        vaultPurged: false,
        showStrictPreview: false,
      ),
    );

    final result = await protectTextUseCase(
      ProtectTextParams(
        text: event.text,
        mode: state.mode,
        docCategory: event.docCategory,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProtectionStatus.failure,
          errorMessage: failure.message,
          errorCode: failure.code,
        ),
      ),
      (protectionResult) => emit(
        state.copyWith(
          status: ProtectionStatus.success,
          result: protectionResult,
          activeVaults: _trackVaultSession(state.activeVaults, protectionResult),
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onFileSubmitted(
    ProtectionFileSubmitted event,
    Emitter<ProtectionState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProtectionStatus.loading,
        clearOriginalText: true,
        clearError: true,
        clearRehydrate: true,
        clearInfoBanner: true,
        vaultPurged: false,
        showStrictPreview: false,
      ),
    );

    final result = await protectFileUseCase(
      ProtectFileParams(
        filePath: event.filePath,
        fileName: event.fileName,
        fileSizeBytes: event.fileSizeBytes,
        mode: state.mode,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProtectionStatus.failure,
          errorMessage: failure.message,
          errorCode: failure.code,
        ),
      ),
      (protectionResult) => emit(
        state.copyWith(
          status: ProtectionStatus.success,
          result: protectionResult,
          activeVaults: _trackVaultSession(state.activeVaults, protectionResult),
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onRehydrateRequested(
    ProtectionRehydrateRequested event,
    Emitter<ProtectionState> emit,
  ) async {
    final current = state.result;
    if (current == null || current.vaultToken.isEmpty || state.vaultPurged) {
      return;
    }

    emit(state.copyWith(isVaultBusy: true, clearError: true, clearInfoBanner: true));

    final response = await rehydrateVaultUseCase(
      RehydrateVaultParams(
        vaultToken: current.vaultToken,
        protectedText: current.protectedText,
      ),
    );

    response.fold(
      (failure) => emit(
        state.copyWith(
          isVaultBusy: false,
          errorMessage: failure.message,
          errorCode: failure.code,
        ),
      ),
      (rehydrated) => emit(
        state.copyWith(
          isVaultBusy: false,
          rehydrateResult: rehydrated,
          infoBanner:
              'Restored ${rehydrated.tokensRestored} placeholder(s) locally from RAM vault.',
        ),
      ),
    );
  }

  Future<void> _onPurgeVaultRequested(
    ProtectionPurgeVaultRequested event,
    Emitter<ProtectionState> emit,
  ) async {
    final current = state.result;
    if (current == null || current.vaultToken.isEmpty || state.vaultPurged) {
      return;
    }

    emit(state.copyWith(isVaultBusy: true, clearError: true, clearInfoBanner: true));

    final response = await purgeVaultUseCase(current.vaultToken);

    response.fold(
      (failure) => emit(
        state.copyWith(
          isVaultBusy: false,
          errorMessage: failure.message,
          errorCode: failure.code,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isVaultBusy: false,
          vaultPurged: true,
          clearRehydrate: true,
          activeVaults: state.activeVaults
              .where((v) => v.vaultToken != current.vaultToken)
              .toList(),
          infoBanner:
              'Ephemeral RAM vault purged immediately. Zero mappings remain.',
        ),
      ),
    );
  }

  Future<void> _onPurgeSpecificVaultRequested(
    ProtectionPurgeSpecificVaultRequested event,
    Emitter<ProtectionState> emit,
  ) async {
    emit(state.copyWith(isVaultBusy: true, clearError: true, clearInfoBanner: true));
    final response = await purgeVaultUseCase(event.vaultToken);

    response.fold(
      (failure) => emit(
        state.copyWith(
          isVaultBusy: false,
          errorMessage: failure.message,
          errorCode: failure.code,
        ),
      ),
      (_) {
        final purgedCurrent = state.result?.vaultToken == event.vaultToken;
        emit(
          state.copyWith(
            isVaultBusy: false,
            vaultPurged: purgedCurrent ? true : state.vaultPurged,
            clearRehydrate: purgedCurrent,
            activeVaults: state.activeVaults
                .where((v) => v.vaultToken != event.vaultToken)
                .toList(),
            infoBanner: 'Vault session purged from RAM.',
          ),
        );
      },
    );
  }

  Future<void> _onPurgeAllVaultsRequested(
    ProtectionPurgeAllVaultsRequested event,
    Emitter<ProtectionState> emit,
  ) async {
    if (state.activeVaults.isEmpty) return;
    emit(state.copyWith(isVaultBusy: true, clearError: true, clearInfoBanner: true));

    for (final session in List<VaultSession>.from(state.activeVaults)) {
      await purgeVaultUseCase(session.vaultToken);
    }

    emit(
      state.copyWith(
        isVaultBusy: false,
        vaultPurged: true,
        clearRehydrate: true,
        activeVaults: const [],
        infoBanner: 'All ephemeral RAM vaults purged. Zero mappings remain.',
      ),
    );
  }

  void _onStrictPreviewToggled(
    ProtectionStrictPreviewToggled event,
    Emitter<ProtectionState> emit,
  ) {
    emit(state.copyWith(showStrictPreview: event.showStrictPreview));
  }

  void _onResetRequested(
    ProtectionResetRequested event,
    Emitter<ProtectionState> emit,
  ) {
    emit(
      ProtectionState(
        mode: state.mode,
        activeVaults: state.activeVaults,
      ),
    );
  }

  List<VaultSession> _trackVaultSession(
    List<VaultSession> existing,
    ProtectionResult result,
  ) {
    if (result.vaultToken.isEmpty) return existing;
    final now = DateTime.now();
    final filtered =
        existing.where((v) => v.vaultToken != result.vaultToken).toList();
    return [
      VaultSession(
        vaultToken: result.vaultToken,
        requestId: result.requestId,
        entityCount: result.totalEntitiesMasked,
        mode: result.mode,
        source: result.source,
        createdAt: now,
        expiresAt: now.add(defaultVaultTtl),
      ),
      ...filtered,
    ];
  }
}
