import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/engine/local_export_formatter.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_mock_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_remote_datasource.dart';
import 'package:privagate_mobile/features/protection/data/repositories/protection_repository_impl.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_file_usecase.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_text_usecase.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/shield_flow_bloc.dart';

class _MockRemoteDataSource extends Mock
    implements ProtectionRemoteDataSource {}

void main() {
  late _MockRemoteDataSource remoteDataSource;
  late ProtectionMockDataSource mockDataSource;
  late ProtectionLocalEngineDataSource localEngineDataSource;

  setUpAll(() {
    registerFallbackValue(ProtectionMode.financial);
  });

  setUp(() {
    remoteDataSource = _MockRemoteDataSource();
    mockDataSource = ProtectionMockDataSource();
    localEngineDataSource = ProtectionLocalEngineDataSource();
  });

  tearDown(() {
    localEngineDataSource.purgeAll();
  });

  group('TextDirectionHelper BiDi isolation', () {
    test('wraps embedded LTR tokens and numbers with LRI/PDI inside Arabic text',
        () {
      const sample =
          'شكوى من السيد [PERSON_1] (RIB: [RIB_1]) بقيمة 450,000 دج';
      final isolated = TextDirectionHelper.isolateMixedText(sample);
      expect(isolated, contains('\u2066[PERSON_1]\u2069'));
      expect(isolated, contains('\u2066[RIB_1]\u2069'));
      expect(isolated, contains('\u2066450,000\u2069'));
    });
  });

  group('ShieldFlowBloc 6-Step Guided Pipeline', () {
    ShieldFlowBloc buildBloc(ApiMode mode) {
      final repo = ProtectionRepositoryImpl(
        remoteDataSource: remoteDataSource,
        mockDataSource: mockDataSource,
        localEngineDataSource: localEngineDataSource,
        apiMode: mode,
      );
      return ShieldFlowBloc(
        protectTextUseCase: ProtectTextUseCase(repo),
        protectFileUseCase: ProtectFileUseCase(repo),
        localEngineDataSource: localEngineDataSource,
      );
    }

    blocTest<ShieldFlowBloc, ShieldFlowState>(
      'runs full 6-step flow in ApiMode.offline with zero network calls',
      build: () => buildBloc(ApiMode.offline),
      act: (bloc) async {
        bloc.add(const ShieldInputModeChanged(ShieldInputMode.text));
        bloc.add(const ShieldStepChanged(2));
        bloc.add(const ShieldLevelSelected(ProtectionMode.financial));
        bloc.add(const ShieldPipelineStarted());
        await Future<void>.delayed(const Duration(milliseconds: 900));
        bloc.add(const ShieldProceedToEditor());
        bloc.add(
          const ShieldExportConfigUpdated(
            format: ExportFormat.md,
            promptPreset: AiPromptPreset.legalSummary,
          ),
        );
        bloc.add(const ShieldProceedToCertificate());
        await Future<void>.delayed(const Duration(milliseconds: 40));
        bloc.add(const ShieldCertificateReverifyRequested());
      },
      verify: (bloc) {
        verifyNever(
          () => remoteDataSource.protectText(
            text: any(named: 'text'),
            mode: any(named: 'mode'),
            docCategory: any(named: 'docCategory'),
          ),
        );
        expect(bloc.state.step, 6);
        expect(bloc.state.processingProgress, 100);
        expect(bloc.state.rescanPassed, isTrue);
        expect(bloc.state.editRescanPassed, isTrue);
        expect(bloc.state.result?.source, DataSourceType.offline);
        expect(bloc.state.result?.c4Metrics?.leakagePassed, isTrue);
        expect(bloc.state.certificate?.certId, startsWith('CERT-LOCAL-'));
        expect(bloc.state.certReverifyStatus, CertificateReverifyStatus.passed);
        expect(bloc.state.preparedExport?.fullFilename, endsWith('.md'));
      },
    );

    blocTest<ShieldFlowBloc, ShieldFlowState>(
      'supports Step 4 destination enforcement simulation (blocked vs allowed)',
      build: () => buildBloc(ApiMode.offline),
      act: (bloc) async {
        bloc.add(const ShieldInputModeChanged(ShieldInputMode.text));
        bloc.add(const ShieldPipelineStarted());
        await Future<void>.delayed(const Duration(milliseconds: 600));
        bloc.add(const ShieldTestOriginalRequested());
        bloc.add(const ShieldTestProtectedRequested());
      },
      verify: (bloc) {
        expect(bloc.state.step, 4);
        expect(bloc.state.destinationTestStatus, DestinationTestStatus.allowed);
      },
    );

    blocTest<ShieldFlowBloc, ShieldFlowState>(
      'Step 5 post-edit re-scan guard blocks Step 6 if PII is typed and unlocks once masked',
      setUp: () {
        when(
          () => remoteDataSource.protectText(
            text: any(named: 'text'),
            mode: any(named: 'mode'),
            docCategory: any(named: 'docCategory'),
          ),
        ).thenThrow(const NetworkException());
      },
      build: () => buildBloc(ApiMode.hybrid),
      act: (bloc) async {
        bloc.add(const ShieldInputModeChanged(ShieldInputMode.text));
        bloc.add(const ShieldPipelineStarted());
        await Future<void>.delayed(const Duration(milliseconds: 900));
        bloc.add(const ShieldProceedToEditor());
        bloc.add(
          const ShieldProtectedTextEdited(
            'Note: call 0551 23 45 67 immediately',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 360));
        // Attempt Step 6 while leak exists -> stays on Step 5
        bloc.add(const ShieldProceedToCertificate());
        // Mask the phone manually using Mask Selection
        bloc.add(const ShieldCustomSpanMasked(start: 11, end: 24));
        bloc.add(const ShieldProceedToCertificate());
        await Future<void>.delayed(const Duration(milliseconds: 40));
      },
      verify: (bloc) {
        expect(bloc.state.step, 6);
        expect(bloc.state.editRescanPassed, isTrue);
        expect(bloc.state.editedProtectedText, contains('[CUSTOM_1]'));
      },
    );
  });
}
