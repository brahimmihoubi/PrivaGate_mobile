import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/governance/data/datasources/governance_mock_datasource.dart';
import 'package:himayagate_mobile/features/governance/data/datasources/governance_remote_datasource.dart';
import 'package:himayagate_mobile/features/governance/data/repositories/governance_repository_impl.dart';
import 'package:himayagate_mobile/features/governance/domain/usecases/governance_usecases.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_event.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_state.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:mocktail/mocktail.dart';

class MockGovernanceRemoteDataSource extends Mock
    implements GovernanceRemoteDataSource {}

void main() {
  late MockGovernanceRemoteDataSource remoteDataSource;
  late GovernanceMockDataSource mockDataSource;
  late GovernanceRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockGovernanceRemoteDataSource();
    mockDataSource = GovernanceMockDataSource();
    repository = GovernanceRepositoryImpl(
      remoteDataSource: remoteDataSource,
      mockDataSource: mockDataSource,
      apiMode: ApiMode.hybrid,
    );
  });

  group('GovernanceBloc (Master On/Off Toggle & Institution Status)', () {
    GovernanceBloc buildBloc() => GovernanceBloc(
          getTelemetryUseCase: GetTelemetryUseCase(repository),
          toggleGatewayUseCase: ToggleGatewayUseCase(repository),
          updateInstitutionStatusUseCase:
              UpdateInstitutionStatusUseCase(repository),
        );

    blocTest<GovernanceBloc, GovernanceState>(
      'loads SRS 8.B telemetry, toggles master switch OFF, and activates suspended bank',
      setUp: () {
        when(() => remoteDataSource.getTelemetry())
            .thenThrow(const NetworkException());
        when(() => remoteDataSource.toggleGateway(enabled: any(named: 'enabled')))
            .thenThrow(const NetworkException());
        when(
          () => remoteDataSource.updateInstitutionStatus(
            institutionId: any(named: 'institutionId'),
            status: any(named: 'status'),
          ),
        ).thenThrow(const NetworkException());
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const GovernanceTelemetryRequested());
        await Future<void>.delayed(const Duration(milliseconds: 200));
        bloc.add(const GovernanceGatewayToggled(false));
        await Future<void>.delayed(const Duration(milliseconds: 160));
        bloc.add(
          const GovernanceInstitutionStatusChanged(
            institutionId: 4,
            status: 'active',
          ),
        );
      },
      wait: const Duration(milliseconds: 220),
      verify: (bloc) {
        final telemetry = bloc.state.telemetry;
        expect(telemetry, isNotNull);
        expect(telemetry!.source, DataSourceType.mockFallback);
        expect(telemetry.protectionEnabled, isFalse);
        final pil = telemetry.institutions.firstWhere((i) => i.id == 4);
        expect(pil.isActive, isTrue);
        expect(telemetry.summary.activeInstitutions, 4);
        expect(telemetry.summary.suspendedInstitutions, 0);
      },
    );
  });
}
