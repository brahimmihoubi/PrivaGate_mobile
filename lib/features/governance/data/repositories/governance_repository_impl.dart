import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/features/governance/data/datasources/governance_mock_datasource.dart';
import 'package:privagate_mobile/features/governance/data/datasources/governance_remote_datasource.dart';
import 'package:privagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:privagate_mobile/features/governance/domain/entities/telemetry_summary.dart';
import 'package:privagate_mobile/features/governance/domain/repositories/governance_repository.dart';

class GovernanceRepositoryImpl implements GovernanceRepository {
  final GovernanceRemoteDataSource remoteDataSource;
  final GovernanceMockDataSource mockDataSource;
  final RuntimeConfig? runtimeConfig;
  final ApiMode? _fixedApiMode;

  GovernanceRepositoryImpl({
    required this.remoteDataSource,
    required this.mockDataSource,
    this.runtimeConfig,
    ApiMode? apiMode,
  }) : _fixedApiMode = apiMode;

  ApiMode get apiMode =>
      _fixedApiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode;

  @override
  Future<Either<Failure, GovernanceTelemetry>> getTelemetry() async {
    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      return Right(await mockDataSource.getTelemetry());
    }
    try {
      return Right(await remoteDataSource.getTelemetry());
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        return Right(await mockDataSource.getTelemetry());
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleGateway({required bool enabled}) async {
    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      return Right(await mockDataSource.toggleGateway(enabled: enabled));
    }
    try {
      return Right(await remoteDataSource.toggleGateway(enabled: enabled));
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        return Right(await mockDataSource.toggleGateway(enabled: enabled));
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Institution>> updateInstitutionStatus({
    required int institutionId,
    required String status,
  }) async {
    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      return Right(
        await mockDataSource.updateInstitutionStatus(
          institutionId: institutionId,
          status: status,
        ),
      );
    }
    try {
      return Right(
        await remoteDataSource.updateInstitutionStatus(
          institutionId: institutionId,
          status: status,
        ),
      );
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        return Right(
          await mockDataSource.updateInstitutionStatus(
            institutionId: institutionId,
            status: status,
          ),
        );
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
