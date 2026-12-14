import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/institution.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/telemetry_summary.dart';
import 'package:himayagate_mobile/features/governance/domain/repositories/governance_repository.dart';

class GetTelemetryUseCase implements UseCase<GovernanceTelemetry, NoParams> {
  final GovernanceRepository repository;

  const GetTelemetryUseCase(this.repository);

  @override
  Future<Either<Failure, GovernanceTelemetry>> call(NoParams params) {
    return repository.getTelemetry();
  }
}

class ToggleGatewayUseCase implements UseCase<bool, bool> {
  final GovernanceRepository repository;

  const ToggleGatewayUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(bool enabled) {
    return repository.toggleGateway(enabled: enabled);
  }
}

class UpdateInstitutionStatusUseCase
    implements UseCase<Institution, UpdateInstitutionStatusParams> {
  final GovernanceRepository repository;

  const UpdateInstitutionStatusUseCase(this.repository);

  @override
  Future<Either<Failure, Institution>> call(
    UpdateInstitutionStatusParams params,
  ) {
    return repository.updateInstitutionStatus(
      institutionId: params.institutionId,
      status: params.status,
    );
  }
}

class UpdateInstitutionStatusParams extends Equatable {
  final int institutionId;
  final String status;

  const UpdateInstitutionStatusParams({
    required this.institutionId,
    required this.status,
  });

  @override
  List<Object?> get props => [institutionId, status];
}
