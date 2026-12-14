import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/governance/domain/entities/telemetry_summary.dart';

class GovernanceState extends Equatable {
  final bool isLoading;
  final bool isUpdating;
  final GovernanceTelemetry? telemetry;
  final String? errorMessage;
  final String? infoMessage;

  const GovernanceState({
    this.isLoading = false,
    this.isUpdating = false,
    this.telemetry,
    this.errorMessage,
    this.infoMessage,
  });

  GovernanceState copyWith({
    bool? isLoading,
    bool? isUpdating,
    GovernanceTelemetry? telemetry,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return GovernanceState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      telemetry: telemetry ?? this.telemetry,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isUpdating,
        telemetry,
        errorMessage,
        infoMessage,
      ];
}
