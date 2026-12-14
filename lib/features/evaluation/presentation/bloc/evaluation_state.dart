import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/evaluation_report.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

class EvaluationState extends Equatable {
  final bool isLoadingReport;
  final bool isLoadingLogs;
  final EvaluationReport? report;
  final List<AuditLogEntry> auditLogs;
  final DataSourceType logsSource;
  final String piiSearchQuery;
  final int piiSearchMatches;
  final String? errorMessage;

  const EvaluationState({
    this.isLoadingReport = false,
    this.isLoadingLogs = false,
    this.report,
    this.auditLogs = const [],
    this.logsSource = DataSourceType.mockFallback,
    this.piiSearchQuery = '',
    this.piiSearchMatches = 0,
    this.errorMessage,
  });

  EvaluationState copyWith({
    bool? isLoadingReport,
    bool? isLoadingLogs,
    EvaluationReport? report,
    List<AuditLogEntry>? auditLogs,
    DataSourceType? logsSource,
    String? piiSearchQuery,
    int? piiSearchMatches,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EvaluationState(
      isLoadingReport: isLoadingReport ?? this.isLoadingReport,
      isLoadingLogs: isLoadingLogs ?? this.isLoadingLogs,
      report: report ?? this.report,
      auditLogs: auditLogs ?? this.auditLogs,
      logsSource: logsSource ?? this.logsSource,
      piiSearchQuery: piiSearchQuery ?? this.piiSearchQuery,
      piiSearchMatches: piiSearchMatches ?? this.piiSearchMatches,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingReport,
        isLoadingLogs,
        report,
        auditLogs,
        logsSource,
        piiSearchQuery,
        piiSearchMatches,
        errorMessage,
      ];
}
