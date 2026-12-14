import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:privagate_mobile/features/governance/domain/entities/telemetry_summary.dart';

abstract class GovernanceRepository {
  Future<Either<Failure, GovernanceTelemetry>> getTelemetry();
  Future<Either<Failure, bool>> toggleGateway({required bool enabled});
  Future<Either<Failure, Institution>> updateInstitutionStatus({
    required int institutionId,
    required String status,
  });
}
