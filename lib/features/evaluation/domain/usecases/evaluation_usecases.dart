import 'package:dartz/dartz.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';
import 'package:himayagate_mobile/features/evaluation/domain/repositories/evaluation_repository.dart';

class RunEvaluationUseCase implements UseCase<EvaluationReport, NoParams> {
  final EvaluationRepository repository;

  const RunEvaluationUseCase(this.repository);

  @override
  Future<Either<Failure, EvaluationReport>> call(NoParams params) {
    return repository.runEvaluation();
  }
}

class GetAuditLogsUseCase implements UseCase<AuditLogsResult, NoParams> {
  final EvaluationRepository repository;

  const GetAuditLogsUseCase(this.repository);

  @override
  Future<Either<Failure, AuditLogsResult>> call(NoParams params) {
    return repository.getAuditLogs();
  }
}
