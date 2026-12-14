import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';

abstract class EvaluationRepository {
  Future<Either<Failure, EvaluationReport>> runEvaluation();
  Future<Either<Failure, AuditLogsResult>> getAuditLogs();
}
