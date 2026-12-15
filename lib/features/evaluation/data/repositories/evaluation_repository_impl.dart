import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/features/evaluation/data/datasources/evaluation_mock_datasource.dart';
import 'package:privagate_mobile/features/evaluation/data/datasources/evaluation_remote_datasource.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';
import 'package:privagate_mobile/features/evaluation/domain/repositories/evaluation_repository.dart';

class EvaluationRepositoryImpl implements EvaluationRepository {
  final EvaluationRemoteDataSource remoteDataSource;
  final EvaluationMockDataSource mockDataSource;
  final RuntimeConfig? runtimeConfig;
  final ApiMode? _fixedApiMode;

  EvaluationRepositoryImpl({
    required this.remoteDataSource,
    required this.mockDataSource,
    this.runtimeConfig,
    ApiMode? apiMode,
  }) : _fixedApiMode = apiMode;

  ApiMode get apiMode =>
      _fixedApiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode;

  @override
  Future<Either<Failure, EvaluationReport>> runEvaluation() async {
    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      return Right(await mockDataSource.runEvaluation());
    }
    try {
      return Right(await remoteDataSource.runEvaluation());
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        return Right(await mockDataSource.runEvaluation());
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, AuditLogsResult>> getAuditLogs() async {
    if (apiMode == ApiMode.mock || apiMode == ApiMode.offline) {
      return Right(await mockDataSource.getAuditLogs());
    }
    try {
      return Right(await remoteDataSource.getAuditLogs());
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        return Right(await mockDataSource.getAuditLogs());
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
