import 'package:dio/dio.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/evaluation/data/models/audit_log_entry_model.dart';
import 'package:himayagate_mobile/features/evaluation/data/models/evaluation_report_model.dart';
import 'package:himayagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

abstract class EvaluationRemoteDataSource {
  Future<EvaluationReportModel> runEvaluation();
  Future<AuditLogsResult> getAuditLogs();
}

class EvaluationRemoteDataSourceImpl implements EvaluationRemoteDataSource {
  final Dio _dio;

  const EvaluationRemoteDataSourceImpl(this._dio);

  @override
  Future<EvaluationReportModel> runEvaluation() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.evaluationRun,
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Empty response from /evaluation/run.');
      }
      return EvaluationReportModel.fromJson(
        body,
        fallbackSource: DataSourceType.live,
      );
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<AuditLogsResult> getAuditLogs() async {
    try {
      final response = await _dio.get<dynamic>(ApiConstants.auditLogs);
      final raw = response.data;
      final List<dynamic> items;
      var source = DataSourceType.live;

      if (raw is List) {
        items = raw;
      } else if (raw is Map<String, dynamic>) {
        items = (raw['data'] as List<dynamic>?) ??
            (raw['logs'] as List<dynamic>?) ??
            const [];
        if (raw['source'] != null) {
          source = DataSourceType.fromApi(raw['source'] as String?);
        }
      } else {
        items = const [];
      }

      final entries = items
          .whereType<Map<String, dynamic>>()
          .map(AuditLogEntryModel.fromJson)
          .toList();

      return AuditLogsResult(entries: entries, source: source);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  AppException _mapDio(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const UnauthorizedException();
    if (status == 403) return const InstitutionSuspendedException();
    if (status == 503) return const GatewayDisabledException();
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError ||
        status == 404 ||
        status == 502) {
      return const NetworkException();
    }
    return ServerException(
      'Evaluation service error.',
      statusCode: status,
    );
  }
}
