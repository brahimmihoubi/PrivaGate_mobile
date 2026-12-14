import 'package:dartz/dartz.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';

abstract class EvaluationRepository {
  Future<Either<Failure, EvaluationReport>> runEvaluation();
  Future<Either<Failure, AuditLogsResult>> getAuditLogs();
}
