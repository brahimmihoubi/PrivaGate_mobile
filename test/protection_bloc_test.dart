import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/features/protection/data/datasources/protection_mock_datasource.dart';
import 'package:himayagate_mobile/features/protection/data/datasources/protection_remote_datasource.dart';
import 'package:himayagate_mobile/features/protection/data/repositories/protection_repository_impl.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/synthetic_preset.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/protect_file_usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/protect_text_usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/usecases/vault_usecases.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:mocktail/mocktail.dart';

class MockProtectionRemoteDataSource extends Mock
    implements ProtectionRemoteDataSource {}

void main() {
  late MockProtectionRemoteDataSource remoteDataSource;
  late ProtectionMockDataSource mockDataSource;
  late ProtectionRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(ProtectionMode.financial);
  });

  setUp(() {
    remoteDataSource = MockProtectionRemoteDataSource();
    mockDataSource = ProtectionMockDataSource();
    repository = ProtectionRepositoryImpl(
      remoteDataSource: remoteDataSource,
      mockDataSource: mockDataSource,
      apiMode: ApiMode.hybrid,
    );
  });

  group('ProtectionRepositoryImpl (Hybrid Live-First + Mock Fallback)', () {
    test('falls back to canonical Section 8.A mock payload when remote times out',
        () async {
      when(
        () => remoteDataSource.protectText(
          text: any(named: 'text'),
          mode: any(named: 'mode'),
          docCategory: any(named: 'docCategory'),
        ),
      ).thenThrow(const NetworkException());

      final canonicalText = SyntheticPreset.presets.first.text;
      final either = await repository.protectText(
        text: canonicalText,
        mode: ProtectionMode.financial,
      );

      expect(either.isRight(), isTrue);
      either.fold(
        (l) => fail('Expected Right, got $l'),
        (result) {
          expect(result.source, DataSourceType.mockFallback);
          expect(result.requestId, 'req-9f4a-8421');
          expect(result.countsByType['RIB'], 2);
          expect(result.countsByType['PERSON'], 2);
          expect(result.countsByType['PHONE_DZ'], 1);
          expect(result.protectedText, contains('[RIB_1]'));
          expect(result.protectedText, contains('450,000 دج'));
        },
      );
    });

    test('never swallows 422 ScannedPdfException with mock fallback', () async {
      when(
        () => remoteDataSource.protectFile(
          filePath: any(named: 'filePath'),
          fileName: any(named: 'fileName'),
          mode: any(named: 'mode'),
        ),
      ).thenThrow(const ScannedPdfException());

      final either = await repository.protectFile(
        filePath: '/tmp/scan.pdf',
        fileName: 'scan.pdf',
        fileSizeBytes: 1024,
        mode: ProtectionMode.financial,
      );

      expect(either.isLeft(), isTrue);
      either.fold(
        (failure) => expect(failure, isA<ScannedPdfFailure>()),
        (_) => fail('Expected Left(ScannedPdfFailure)'),
      );
    });
  });

  group('ProtectionBloc', () {
    ProtectionBloc buildBloc() => ProtectionBloc(
          protectTextUseCase: ProtectTextUseCase(repository),
          protectFileUseCase: ProtectFileUseCase(repository),
          rehydrateVaultUseCase: RehydrateVaultUseCase(repository),
          purgeVaultUseCase: PurgeVaultUseCase(repository),
        );

    blocTest<ProtectionBloc, ProtectionState>(
      'emits loading -> success with mock fallback, then rehydrates and purges vault',
      setUp: () {
        when(
          () => remoteDataSource.protectText(
            text: any(named: 'text'),
            mode: any(named: 'mode'),
            docCategory: any(named: 'docCategory'),
          ),
        ).thenThrow(const NetworkException());
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(
          ProtectionTextSubmitted(text: SyntheticPreset.presets.first.text),
        );
        await Future<void>.delayed(const Duration(milliseconds: 250));
        bloc.add(const ProtectionRehydrateRequested());
        await Future<void>.delayed(const Duration(milliseconds: 200));
        bloc.add(const ProtectionPurgeVaultRequested());
      },
      wait: const Duration(milliseconds: 250),
      verify: (bloc) {
        expect(bloc.state.status, ProtectionStatus.success);
        expect(bloc.state.result?.source, DataSourceType.mockFallback);
        expect(bloc.state.vaultPurged, isTrue);
      },
    );
  });
}
