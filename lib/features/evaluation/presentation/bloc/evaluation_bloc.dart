import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/evaluation/domain/usecases/evaluation_usecases.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';

class EvaluationBloc extends Bloc<EvaluationEvent, EvaluationState> {
  final RunEvaluationUseCase runEvaluationUseCase;
  final GetAuditLogsUseCase getAuditLogsUseCase;

  EvaluationBloc({
    required this.runEvaluationUseCase,
    required this.getAuditLogsUseCase,
  }) : super(const EvaluationState()) {
    on<EvaluationLoadRequested>(_onLoadReport);
    on<AuditLogsLoadRequested>(_onLoadLogs);
    on<ZeroPiiSearchChanged>(_onSearchChanged);
  }

  Future<void> _onLoadReport(
    EvaluationLoadRequested event,
    Emitter<EvaluationState> emit,
  ) async {
    emit(state.copyWith(isLoadingReport: true, clearError: true));
    final result = await runEvaluationUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingReport: false,
          errorMessage: failure.message,
        ),
      ),
      (report) => emit(
        state.copyWith(
          isLoadingReport: false,
          report: report,
        ),
      ),
    );
  }

  Future<void> _onLoadLogs(
    AuditLogsLoadRequested event,
    Emitter<EvaluationState> emit,
  ) async {
    emit(state.copyWith(isLoadingLogs: true, clearError: true));
    final result = await getAuditLogsUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingLogs: false,
          errorMessage: failure.message,
        ),
      ),
      (logsResult) {
        final matches = _countMatches(state.piiSearchQuery, logsResult.entries);
        emit(
          state.copyWith(
            isLoadingLogs: false,
            auditLogs: logsResult.entries,
            logsSource: logsResult.source,
            piiSearchMatches: matches,
          ),
        );
      },
    );
  }

  void _onSearchChanged(
    ZeroPiiSearchChanged event,
    Emitter<EvaluationState> emit,
  ) {
    final query = event.query.trim();
    final matches = _countMatches(query, state.auditLogs);
    emit(
      state.copyWith(
        piiSearchQuery: query,
        piiSearchMatches: matches,
      ),
    );
  }

  int _countMatches(String query, List<dynamic> entries) {
    if (query.isEmpty) return 0;
    final lower = query.toLowerCase();
    var hits = 0;
    for (final entry in state.auditLogs) {
      if (entry.toSearchableMetadataString().toLowerCase().contains(lower)) {
        hits++;
      }
    }
    return hits;
  }
}
