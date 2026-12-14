import 'package:dio/dio.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/error/exceptions.dart';
import 'package:himayagate_mobile/features/protection/data/models/protection_result_model.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

abstract class ProtectionRemoteDataSource {
  Future<ProtectionResultModel> protectText({
    required String text,
    required ProtectionMode mode,
    String docCategory = 'text',
  });

  Future<ProtectionResultModel> protectFile({
    required String filePath,
    required String fileName,
    required ProtectionMode mode,
  });

  Future<RehydrateResultModel> rehydrate({
    required String vaultToken,
    required String protectedText,
  });

  Future<bool> purgeVault({required String vaultToken});
}

class ProtectionRemoteDataSourceImpl implements ProtectionRemoteDataSource {
  final Dio _dio;

  const ProtectionRemoteDataSourceImpl(this._dio);

  @override
  Future<ProtectionResultModel> protectText({
    required String text,
    required ProtectionMode mode,
    String docCategory = 'text',
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.protectText,
        data: {
          'text': text,
          'mode': mode.apiValue,
          'doc_category': docCategory,
        },
      );

      final body = response.data;
      if (body == null) {
        throw const ServerException('Empty response from /protect/text.');
      }
      return ProtectionResultModel.fromJson(
        body,
        fallbackSource: DataSourceType.live,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<ProtectionResultModel> protectFile({
    required String filePath,
    required String fileName,
    required ProtectionMode mode,
  }) async {
    try {
      final formData = FormData.fromMap({
        'mode': mode.apiValue,
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.protectFile,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final body = response.data;
      if (body == null) {
        throw const ServerException('Empty response from /protect/file.');
      }
      return ProtectionResultModel.fromJson(
        body,
        fallbackSource: DataSourceType.live,
        sourceFileName: fileName,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<RehydrateResultModel> rehydrate({
    required String vaultToken,
    required String protectedText,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.vaultRehydrate,
        data: {
          'vault_token': vaultToken,
          'protected_text': protectedText,
        },
      );
      return RehydrateResultModel.fromJson(
        response.data ?? <String, dynamic>{},
        source: DataSourceType.live,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<bool> purgeVault({required String vaultToken}) async {
    try {
      final response = await _dio.delete<Map<String, dynamic>>(
        ApiConstants.vaultPurge(vaultToken),
      );
      return (response.data?['purged'] as bool?) ?? true;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  AppException _mapDioException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final serverCode = (data is Map<String, dynamic>)
        ? (data['code'] as String?) ?? (data['error'] as String?)
        : null;
    final serverMessage = (data is Map<String, dynamic>)
        ? (data['message'] as String?)
        : null;

    if (status == 422 &&
        (serverCode == 'SCANNED_PDF_UNSUPPORTED' ||
            (serverMessage?.toLowerCase().contains('scanned') ?? false))) {
      return ScannedPdfException(
        serverMessage ??
            'Scanned image-only PDF detected (0 extractable characters). OCR is Phase 2.',
      );
    }
    if (status == 403) {
      return InstitutionSuspendedException(
        serverMessage ??
            'Your institution is suspended in the Government Oversight Console.',
      );
    }
    if (status == 503) {
      return GatewayDisabledException(
        serverMessage ??
            'HimayaGate global protection switch is currently turned OFF.',
      );
    }
    if (status == 401) {
      return UnauthorizedException(
        serverMessage ?? 'Session expired. Please sign in again.',
      );
    }
    if (status == 413) {
      return FileTooLargeException(
        serverMessage ?? 'Uploaded document exceeds the 5 MB limit.',
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError ||
        status == 404 ||
        status == 502) {
      return const NetworkException();
    }
    return ServerException(
      serverMessage ?? 'Protection engine returned an unexpected error.',
      statusCode: status,
    );
  }
}
