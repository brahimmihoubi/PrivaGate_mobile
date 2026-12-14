import 'package:dartz/dartz.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/telemetry_summary.dart';

abstract class GovernanceRepository {
  Future<Either<Failure, GovernanceTelemetry>> getTelemetry();
  Future<Either<Failure, bool>> toggleGateway({required bool enabled});
  Future<Either<Failure, Institution>> updateInstitutionStatus({
    required int institutionId,
    required String status,
  });
}
