import 'package:equatable/equatable.dart';

abstract class EvaluationEvent extends Equatable {
  const EvaluationEvent();

  @override
  List<Object?> get props => [];
}

class EvaluationLoadRequested extends EvaluationEvent {
  const EvaluationLoadRequested();
}

class AuditLogsLoadRequested extends EvaluationEvent {
  const AuditLogsLoadRequested();
}

class ZeroPiiSearchChanged extends EvaluationEvent {
  final String query;

  const ZeroPiiSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}
