import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class EntityMetric extends Equatable {
  final String type;
  final int tp;
  final int fp;
  final int fn;
  final double precision;
  final double recall;
  final double f1;

  const EntityMetric({
    required this.type,
    required this.tp,
    required this.fp,
    required this.fn,
    required this.precision,
    required this.recall,
    required this.f1,
  });

  @override
  List<Object?> get props => [type, tp, fp, fn, precision, recall, f1];
}

class UtilityLossMetrics extends Equatable {
  final String rubric;
  final double originalSyntheticPct;
  final double balancedProtectedPct;
  final double strictOvermaskedPct;

  const UtilityLossMetrics({
    required this.rubric,
    required this.originalSyntheticPct,
    required this.balancedProtectedPct,
    required this.strictOvermaskedPct,
  });

  @override
  List<Object?> get props => [
        rubric,
        originalSyntheticPct,
        balancedProtectedPct,
        strictOvermaskedPct,
      ];
}

class EvaluationReport extends Equatable {
  final DataSourceType source;
  final String datasetVersion;
  final double macroPrecision;
  final double macroRecall;
  final double macroF1;
  final List<EntityMetric> byEntity;
  final UtilityLossMetrics utilityLoss;

  const EvaluationReport({
    required this.source,
    required this.datasetVersion,
    required this.macroPrecision,
    required this.macroRecall,
    required this.macroF1,
    required this.byEntity,
    required this.utilityLoss,
  });

  @override
  List<Object?> get props => [
        source,
        datasetVersion,
        macroPrecision,
        macroRecall,
        macroF1,
        byEntity,
        utilityLoss,
      ];
}
