import 'package:himayagate_mobile/features/evaluation/data/models/audit_log_entry_model.dart';
import 'package:himayagate_mobile/features/evaluation/data/models/evaluation_report_model.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Canonical Mock Fallback DataSource matching SRS Sections 8.C & 8.D 1:1.
class EvaluationMockDataSource {
  static const Map<String, dynamic> canonicalSection8CPayload = {
    'source': 'mock_fallback',
    'dataset_version': 'DZ-Synthetic-v1.0 (25 FR/AR Docs — Simulated Baseline)',
    'detection_metrics': {
      'macro_precision': 0.94,
      'macro_recall': 0.97,
      'macro_f1': 0.95,
      'by_entity': [
        {
          'type': 'RIB',
          'tp': 22,
          'fp': 0,
          'fn': 0,
          'precision': 1.00,
          'recall': 1.00,
          'f1': 1.00,
        },
        {
          'type': 'CCP',
          'tp': 15,
          'fp': 1,
          'fn': 0,
          'precision': 0.94,
          'recall': 1.00,
          'f1': 0.97,
        },
        {
          'type': 'NIF_NIN',
          'tp': 18,
          'fp': 0,
          'fn': 1,
          'precision': 1.00,
          'recall': 0.95,
          'f1': 0.97,
        },
        {
          'type': 'CARD_LUHN',
          'tp': 12,
          'fp': 0,
          'fn': 0,
          'precision': 1.00,
          'recall': 1.00,
          'f1': 1.00,
        },
        {
          'type': 'PHONE_DZ',
          'tp': 24,
          'fp': 1,
          'fn': 0,
          'precision': 0.96,
          'recall': 1.00,
          'f1': 0.98,
        },
        {
          'type': 'PERSON_FR_AR',
          'tp': 38,
          'fp': 4,
          'fn': 3,
          'precision': 0.90,
          'recall': 0.93,
          'f1': 0.91,
        },
      ],
    },
    'utility_loss': {
      'rubric':
          '4 operational fields preserved: Intent, Amount (DZD), Entity Coreference, Date/Urgency',
      'original_synthetic_pct': 100.0,
      'balanced_protected_pct': 96.0,
      'strict_overmasked_pct': 48.0,
    },
  };

  static const List<Map<String, dynamic>> canonicalSection8DPayload = [
    {
      'timestamp': '2026-12-14T01:32:10Z',
      'request_uuid': 'req-9f4a-8421',
      'bank': 'BNA-DZ',
      'channel': 'mobile',
      'source_ip': '41.111.18.42',
      'mode': 'balanced',
      'action': 'protected',
      'counts': {'PERSON': 2, 'RIB': 2, 'PHONE_DZ': 1},
      'latency_ms': 2.4,
      'raw_pii_stored': false,
    },
    {
      'timestamp': '2026-12-14T01:31:48Z',
      'request_uuid': 'req-8c1d-7704',
      'bank': 'CPA-DZ',
      'channel': 'proxy',
      'source_ip': '105.235.42.19',
      'mode': 'balanced',
      'action': 'protected',
      'counts': {'NIF': 1, 'CCP': 1, 'EMAIL': 1},
      'latency_ms': 1.9,
      'raw_pii_stored': false,
    },
    {
      'timestamp': '2026-12-14T01:30:05Z',
      'request_uuid': 'req-7b0e-6512',
      'bank': 'PIL-DZ',
      'channel': 'web',
      'source_ip': '41.107.9.11',
      'mode': 'strict',
      'action': 'blocked',
      'counts': <String, int>{},
      'latency_ms': 0.4,
      'raw_pii_stored': false,
    },
  ];

  Future<EvaluationReportModel> runEvaluation() async {
    await Future<void>.delayed(const Duration(milliseconds: 160));
    return EvaluationReportModel.fromJson(
      canonicalSection8CPayload,
      fallbackSource: DataSourceType.mockFallback,
    );
  }

  Future<AuditLogsResult> getAuditLogs() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final entries =
        canonicalSection8DPayload.map(AuditLogEntryModel.fromJson).toList();
    return AuditLogsResult(
      entries: entries,
      source: DataSourceType.mockFallback,
    );
  }
}
