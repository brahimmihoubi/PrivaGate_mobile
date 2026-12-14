import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/governance/domain/usecases/governance_usecases.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_event.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_state.dart';

class GovernanceBloc extends Bloc<GovernanceEvent, GovernanceState> {
  final GetTelemetryUseCase getTelemetryUseCase;
  final ToggleGatewayUseCase toggleGatewayUseCase;
  final UpdateInstitutionStatusUseCase updateInstitutionStatusUseCase;

  GovernanceBloc({
    required this.getTelemetryUseCase,
    required this.toggleGatewayUseCase,
    required this.updateInstitutionStatusUseCase,
  }) : super(const GovernanceState()) {
    on<GovernanceTelemetryRequested>(_onLoadTelemetry);
    on<GovernanceGatewayToggled>(_onToggleGateway);
    on<GovernanceInstitutionStatusChanged>(_onInstitutionStatusChanged);
  }

  Future<void> _onLoadTelemetry(
    GovernanceTelemetryRequested event,
    Emitter<GovernanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearInfo: true));
    final result = await getTelemetryUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (telemetry) => emit(
        state.copyWith(isLoading: false, telemetry: telemetry),
      ),
    );
  }

  Future<void> _onToggleGateway(
    GovernanceGatewayToggled event,
    Emitter<GovernanceState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true, clearInfo: true));
    final result = await toggleGatewayUseCase(event.enabled);
    result.fold(
      (failure) => emit(
        state.copyWith(isUpdating: false, errorMessage: failure.message),
      ),
      (enabled) {
        final updated = state.telemetry?.copyWith(protectionEnabled: enabled);
        emit(
          state.copyWith(
            isUpdating: false,
            telemetry: updated,
            infoMessage: enabled
                ? 'Global protection gateway turned ON.'
                : 'Global protection gateway turned OFF.',
          ),
        );
      },
    );
  }

  Future<void> _onInstitutionStatusChanged(
    GovernanceInstitutionStatusChanged event,
    Emitter<GovernanceState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true, clearInfo: true));
    final result = await updateInstitutionStatusUseCase(
      UpdateInstitutionStatusParams(
        institutionId: event.institutionId,
        status: event.status,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isUpdating: false, errorMessage: failure.message),
      ),
      (updatedInst) {
        final current = state.telemetry;
        if (current == null) {
          emit(state.copyWith(isUpdating: false));
          return;
        }
        final updatedList = current.institutions
            .map((i) => i.id == updatedInst.id ? updatedInst : i)
            .toList();
        final activeCount = updatedList.where((i) => i.isActive).length;
        final suspendedCount = updatedList.length - activeCount;

        emit(
          state.copyWith(
            isUpdating: false,
            telemetry: current.copyWith(
              institutions: updatedList,
              summary: current.summary.copyWith(
                activeInstitutions: activeCount,
                suspendedInstitutions: suspendedCount,
              ),
            ),
            infoMessage:
                '${updatedInst.code} is now ${updatedInst.status.toUpperCase()}.',
          ),
        );
      },
    );
  }
}
