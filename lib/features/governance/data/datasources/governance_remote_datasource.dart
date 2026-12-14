import 'package:dio/dio.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/governance/data/models/institution_model.dart';
import 'package:himayagate_mobile/features/governance/data/models/telemetry_summary_model.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

abstract class GovernanceRemoteDataSource {
  Future<GovernanceTelemetryModel> getTelemetry();
  Future<bool> toggleGateway({required bool enabled});
  Future<InstitutionModel> updateInstitutionStatus({
    required int institutionId,
    required String status,
  });
}

class GovernanceRemoteDataSourceImpl implements GovernanceRemoteDataSource {
  final Dio _dio;

  const GovernanceRemoteDataSourceImpl(this._dio);

  @override
  Future<GovernanceTelemetryModel> getTelemetry() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.govTelemetry,
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Empty response from /gov/telemetry.');
      }
      return GovernanceTelemetryModel.fromJson(
        body,
        fallbackSource: DataSourceType.live,
      );
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<bool> toggleGateway({required bool enabled}) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.govToggle,
        data: {'protection_enabled': enabled},
      );
      return (response.data?['protection_enabled'] as bool?) ?? enabled;
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<InstitutionModel> updateInstitutionStatus({
    required int institutionId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.govInstitutionStatus(institutionId),
        data: {'status': status},
      );
      final body = response.data ?? <String, dynamic>{};
      final instMap = (body['institution'] is Map<String, dynamic>)
          ? body['institution'] as Map<String, dynamic>
          : body;
      return InstitutionModel.fromJson(instMap);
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
      'Governance service error.',
      statusCode: status,
    );
  }
}
