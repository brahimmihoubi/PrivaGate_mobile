import 'package:get_it/get_it.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/network/auth_interceptor.dart';
import 'package:privagate_mobile/core/network/dio_client.dart';
import 'package:privagate_mobile/core/network/token_storage.dart';
import 'package:privagate_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:privagate_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:privagate_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:privagate_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:privagate_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:privagate_mobile/features/evaluation/data/datasources/evaluation_mock_datasource.dart';
import 'package:privagate_mobile/features/evaluation/data/datasources/evaluation_remote_datasource.dart';
import 'package:privagate_mobile/features/evaluation/data/repositories/evaluation_repository_impl.dart';
import 'package:privagate_mobile/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:privagate_mobile/features/evaluation/domain/usecases/evaluation_usecases.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/governance/data/datasources/governance_mock_datasource.dart';
import 'package:privagate_mobile/features/governance/data/datasources/governance_remote_datasource.dart';
import 'package:privagate_mobile/features/governance/data/repositories/governance_repository_impl.dart';
import 'package:privagate_mobile/features/governance/domain/repositories/governance_repository.dart';
import 'package:privagate_mobile/features/governance/domain/usecases/governance_usecases.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_mock_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_remote_datasource.dart';
import 'package:privagate_mobile/features/protection/data/repositories/protection_repository_impl.dart';
import 'package:privagate_mobile/features/protection/domain/repositories/protection_repository.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_file_usecase.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_text_usecase.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/vault_usecases.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/shield_flow_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<RuntimeConfig>(() => RuntimeConfig(sl()));
  final localeController = LocaleController(sl<RuntimeConfig>());
  await localeController.init();
  sl.registerSingleton<LocaleController>(localeController);
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage(sl()));
  sl.registerLazySingleton<AuthInterceptor>(() => AuthInterceptor(sl()));
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      authInterceptor: sl(),
      runtimeConfig: sl(),
    ),
  );

  // Feature: Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<AuthMockDataSource>(() => AuthMockDataSource());
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      mockDataSource: sl(),
      tokenStorage: sl(),
      runtimeConfig: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LoginDemoUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      loginDemoUseCase: sl(),
      getCurrentUserUseCase: sl(),
      logoutUseCase: sl(),
      onSessionCleared: () => sl<ProtectionLocalEngineDataSource>().purgeAll(),
    ),
  );

  // Feature: Protection
  sl.registerLazySingleton<ProtectionRemoteDataSource>(
    () => ProtectionRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<ProtectionMockDataSource>(
    () => ProtectionMockDataSource(),
  );
  sl.registerLazySingleton<ProtectionLocalEngineDataSource>(
    () => ProtectionLocalEngineDataSource(),
  );
  sl.registerLazySingleton<ProtectionRepository>(
    () => ProtectionRepositoryImpl(
      remoteDataSource: sl(),
      mockDataSource: sl(),
      localEngineDataSource: sl(),
      runtimeConfig: sl(),
    ),
  );
  sl.registerLazySingleton(() => ProtectTextUseCase(sl()));
  sl.registerLazySingleton(() => ProtectFileUseCase(sl()));
  sl.registerLazySingleton(() => RehydrateVaultUseCase(sl()));
  sl.registerLazySingleton(() => PurgeVaultUseCase(sl()));
  sl.registerFactory(
    () => ProtectionBloc(
      protectTextUseCase: sl(),
      protectFileUseCase: sl(),
      rehydrateVaultUseCase: sl(),
      purgeVaultUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => ShieldFlowBloc(
      protectTextUseCase: sl(),
      protectFileUseCase: sl(),
      localEngineDataSource: sl(),
    ),
  );

  // Feature: Evaluation & Zero-Leakage Audit
  sl.registerLazySingleton<EvaluationRemoteDataSource>(
    () => EvaluationRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<EvaluationMockDataSource>(
    () => EvaluationMockDataSource(),
  );
  sl.registerLazySingleton<EvaluationRepository>(
    () => EvaluationRepositoryImpl(
      remoteDataSource: sl(),
      mockDataSource: sl(),
      runtimeConfig: sl(),
    ),
  );
  sl.registerLazySingleton(() => RunEvaluationUseCase(sl()));
  sl.registerLazySingleton(() => GetAuditLogsUseCase(sl()));
  sl.registerFactory(
    () => EvaluationBloc(
      runEvaluationUseCase: sl(),
      getAuditLogsUseCase: sl(),
    ),
  );

  // Feature: Governance & Command Dashboard
  sl.registerLazySingleton<GovernanceRemoteDataSource>(
    () => GovernanceRemoteDataSourceImpl(sl<DioClient>().dio),
  );
  sl.registerLazySingleton<GovernanceMockDataSource>(
    () => GovernanceMockDataSource(),
  );
  sl.registerLazySingleton<GovernanceRepository>(
    () => GovernanceRepositoryImpl(
      remoteDataSource: sl(),
      mockDataSource: sl(),
      runtimeConfig: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetTelemetryUseCase(sl()));
  sl.registerLazySingleton(() => ToggleGatewayUseCase(sl()));
  sl.registerLazySingleton(() => UpdateInstitutionStatusUseCase(sl()));
  sl.registerFactory(
    () => GovernanceBloc(
      getTelemetryUseCase: sl(),
      toggleGatewayUseCase: sl(),
      updateInstitutionStatusUseCase: sl(),
    ),
  );
}
