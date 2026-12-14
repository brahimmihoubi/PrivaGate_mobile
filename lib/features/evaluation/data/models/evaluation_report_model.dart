import 'package:himayagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class EvaluationReportModel extends EvaluationReport {
  const EvaluationReportModel({
    required super.source,
    required super.datasetVersion,
    required super.macroPrecision,
    required super.macroRecall,
    required super.macroF1,
    required super.byEntity,
    required super.utilityLoss,
  });

  factory EvaluationReportModel.fromJson(
    Map<String, dynamic> json, {
    DataSourceType fallbackSource = DataSourceType.live,
  }) {
    final detection =
        (json['detection_metrics'] as Map<String, dynamic>?) ?? json;
    final rawByEntity = (detection['by_entity'] as List<dynamic>?) ?? const [];

    final byEntity = rawByEntity.whereType<Map<String, dynamic>>().map((e) {
      return EntityMetric(
        type: (e['type'] as String?) ?? 'UNKNOWN',
        tp: (e['tp'] as num?)?.toInt() ?? 0,
        fp: (e['fp'] as num?)?.toInt() ?? 0,
        fn: (e['fn'] as num?)?.toInt() ?? 0,
        precision: (e['precision'] as num?)?.toDouble() ?? 0.0,
        recall: (e['recall'] as num?)?.toDouble() ?? 0.0,
        f1: (e['f1'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();

    final utility = (json['utility_loss'] as Map<String, dynamic>?) ?? const {};
    final utilityMetrics = UtilityLossMetrics(
      rubric: (utility['rubric'] as String?) ??
          '4 operational fields preserved: Intent, Amount (DZD), Entity Coreference, Date/Urgency',
      originalSyntheticPct:
          (utility['original_synthetic_pct'] as num?)?.toDouble() ?? 100.0,
      balancedProtectedPct:
          (utility['balanced_protected_pct'] as num?)?.toDouble() ?? 96.0,
      strictOvermaskedPct:
          (utility['strict_overmasked_pct'] as num?)?.toDouble() ?? 48.0,
    );

    return EvaluationReportModel(
      source: json['source'] != null
          ? DataSourceType.fromApi(json['source'] as String?)
          : fallbackSource,
      datasetVersion: (json['dataset_version'] as String?) ??
          'DZ-Synthetic-v1.0 (25 FR/AR Docs)',
      macroPrecision: (detection['macro_precision'] as num?)?.toDouble() ?? 0.0,
      macroRecall: (detection['macro_recall'] as num?)?.toDouble() ?? 0.0,
      macroF1: (detection['macro_f1'] as num?)?.toDouble() ?? 0.0,
      byEntity: byEntity,
      utilityLoss: utilityMetrics,
    );
  }
}
