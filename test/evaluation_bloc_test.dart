import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/evaluation/data/datasources/evaluation_mock_datasource.dart';
import 'package:himayagate_mobile/features/evaluation/data/datasources/evaluation_remote_datasource.dart';
import 'package:himayagate_mobile/features/evaluation/data/repositories/evaluation_repository_impl.dart';
import 'package:himayagate_mobile/features/evaluation/domain/usecases/evaluation_usecases.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:mocktail/mocktail.dart';

class MockEvaluationRemoteDataSource extends Mock
    implements EvaluationRemoteDataSource {}

void main() {
  late MockEvaluationRemoteDataSource remoteDataSource;
  late EvaluationMockDataSource mockDataSource;
  late EvaluationRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockEvaluationRemoteDataSource();
    mockDataSource = EvaluationMockDataSource();
    repository = EvaluationRepositoryImpl(
      remoteDataSource: remoteDataSource,
      mockDataSource: mockDataSource,
      apiMode: ApiMode.hybrid,
    );
  });

  group('EvaluationBloc (SRS Section 8.C & 8.D Hybrid Fallback + Zero-PII Search)',
      () {
    EvaluationBloc buildBloc() => EvaluationBloc(
          runEvaluationUseCase: RunEvaluationUseCase(repository),
          getAuditLogsUseCase: GetAuditLogsUseCase(repository),
        );

    blocTest<EvaluationBloc, EvaluationState>(
      'falls back to SRS 8.C & 8.D payloads on timeout and returns 0 matches for masked PII',
      setUp: () {
        when(() => remoteDataSource.runEvaluation())
            .thenThrow(const NetworkException());
        when(() => remoteDataSource.getAuditLogs())
            .thenThrow(const NetworkException());
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const EvaluationLoadRequested());
        bloc.add(const AuditLogsLoadRequested());
        await Future<void>.delayed(const Duration(milliseconds: 220));
        bloc.add(const ZeroPiiSearchChanged('كريم بن علي'));
      },
      wait: const Duration(milliseconds: 220),
      verify: (bloc) {
        expect(bloc.state.report?.source, DataSourceType.mockFallback);
        expect(bloc.state.report?.macroRecall, 0.97);
        expect(bloc.state.report?.macroPrecision, 0.94);
        expect(bloc.state.report?.utilityLoss.balancedProtectedPct, 96.0);
        expect(bloc.state.report?.utilityLoss.strictOvermaskedPct, 48.0);
        expect(bloc.state.auditLogs.length, 3);
        expect(bloc.state.piiSearchQuery, 'كريم بن علي');
        expect(bloc.state.piiSearchMatches, 0);
      },
    );
  });
}
