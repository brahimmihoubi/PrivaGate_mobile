import 'package:equatable/equatable.dart';

abstract class GovernanceEvent extends Equatable {
  const GovernanceEvent();

  @override
  List<Object?> get props => [];
}

class GovernanceTelemetryRequested extends GovernanceEvent {
  const GovernanceTelemetryRequested();
}

class GovernanceGatewayToggled extends GovernanceEvent {
  final bool enabled;

  const GovernanceGatewayToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class GovernanceInstitutionStatusChanged extends GovernanceEvent {
  final int institutionId;
  final String status;

  const GovernanceInstitutionStatusChanged({
    required this.institutionId,
    required this.status,
  });

  @override
  List<Object?> get props => [institutionId, status];
}
