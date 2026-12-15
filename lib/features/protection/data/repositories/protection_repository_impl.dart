import 'package:dartz/dartz.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/error/exceptions.dart';
import 'package:privagate_mobile/core/error/failures.dart';
import 'package:privagate_mobile/core/security/temp_file_scrubber.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_mock_datasource.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_remote_datasource.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/repositories/protection_repository.dart';

/// Hybrid Live-First + Mock Fallback Repository (SRS Section 3 & Section 7).
///
/// - In [ApiMode.hybrid] (default): attempts the real Laravel/Rust API first
///   with a 2000 ms timeout; if unreachable, seamlessly falls back to the
///   real on-device [ProtectionLocalEngineDataSource] for custom text/TXT/CSV.
/// - In [ApiMode.offline]: runs 100% air-gapped via [ProtectionLocalEngineDataSource].
/// - Explicit governance & validation errors (422 Scanned PDF, 403 Suspended,
///   503 Gateway Off, 401 Unauthorized) are NEVER swallowed by fallback.
class ProtectionRepositoryImpl implements ProtectionRepository {
  final ProtectionRemoteDataSource remoteDataSource;
  final ProtectionMockDataSource mockDataSource;
  final ProtectionLocalEngineDataSource localEngineDataSource;
  final RuntimeConfig? runtimeConfig;
  final ApiMode? _fixedApiMode;

  ProtectionRepositoryImpl({
    required this.remoteDataSource,
    required this.mockDataSource,
    ProtectionLocalEngineDataSource? localEngineDataSource,
    this.runtimeConfig,
    ApiMode? apiMode,
  })  : localEngineDataSource =
            localEngineDataSource ?? ProtectionLocalEngineDataSource(),
        _fixedApiMode = apiMode;

  ApiMode get apiMode =>
      _fixedApiMode ?? runtimeConfig?.apiMode ?? ApiConstants.apiMode;

  @override
  Future<Either<Failure, ProtectionResult>> protectText({
    required String text,
    required ProtectionMode mode,
    String docCategory = 'text',
  }) async {
    if (text.trim().isEmpty) {
      return const Left(
        ValidationFailure('Please enter text or select a banking preset to shield.'),
      );
    }

    if (apiMode == ApiMode.offline) {
      final localResult = await localEngineDataSource.protectText(
        text: text,
        mode: mode,
      );
      return Right(localResult);
    }

    if (apiMode == ApiMode.mock) {
      final mockResult = await mockDataSource.protectText(text: text, mode: mode);
      return Right(mockResult);
    }

    try {
      final result = await remoteDataSource.protectText(
        text: text,
        mode: mode,
        docCategory: docCategory,
      );
      return Right(result);
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        final localFallback = await localEngineDataSource.protectText(
          text: text,
          mode: mode,
        );
        return Right(localFallback);
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, ProtectionResult>> protectFile({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
    required ProtectionMode mode,
  }) async {
    if (fileSizeBytes > ApiConstants.maxUploadBytes) {
      return const Left(
        ValidationFailure(
          'File exceeds the 10 MB local processing limit.',
        ),
      );
    }

    try {
      if (apiMode == ApiMode.offline) {
        try {
          final localResult = await localEngineDataSource.protectFile(
            filePath: filePath,
            fileName: fileName,
            mode: mode,
          );
          return Right(localResult);
        } on AppException catch (e) {
          return Left(_mapExceptionToFailure(e));
        }
      }

      if (apiMode == ApiMode.mock) {
        try {
          final mockResult = await mockDataSource.protectFile(
            fileName: fileName,
            mode: mode,
          );
          return Right(mockResult);
        } on AppException catch (e) {
          return Left(_mapExceptionToFailure(e));
        }
      }

      try {
        final result = await remoteDataSource.protectFile(
          filePath: filePath,
          fileName: fileName,
          mode: mode,
        );
        return Right(result);
      } on NetworkException catch (e) {
        if (apiMode == ApiMode.hybrid) {
          final lower = fileName.toLowerCase();
          if (lower.endsWith('.txt') || lower.endsWith('.csv')) {
            try {
              final localFallback = await localEngineDataSource.protectFile(
                filePath: filePath,
                fileName: fileName,
                mode: mode,
              );
              return Right(localFallback);
            } on AppException catch (localErr) {
              return Left(_mapExceptionToFailure(localErr));
            }
          }
          try {
            final fallback = await mockDataSource.protectFile(
              fileName: fileName,
              mode: mode,
            );
            return Right(fallback);
          } on AppException catch (mockErr) {
            return Left(_mapExceptionToFailure(mockErr));
          }
        }
        return Left(NetworkFailure(e.message));
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    } finally {
      // Zero-Disk-Leakage: delete temporary picker/camera copy immediately.
      await TempFileScrubber.scrubIfTemporary(filePath);
    }
  }

  @override
  Future<Either<Failure, RehydrateResult>> rehydrate({
    required String vaultToken,
    required String protectedText,
  }) async {
    if (apiMode == ApiMode.offline || vaultToken.startsWith('vlt-local-')) {
      try {
        final localResult = await localEngineDataSource.rehydrate(
          vaultToken: vaultToken,
          protectedText: protectedText,
        );
        return Right(localResult);
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    }

    if (apiMode == ApiMode.mock || vaultToken.contains('demo')) {
      try {
        final mockResult = await mockDataSource.rehydrate(
          vaultToken: vaultToken,
          protectedText: protectedText,
        );
        return Right(mockResult);
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    }

    try {
      final result = await remoteDataSource.rehydrate(
        vaultToken: vaultToken,
        protectedText: protectedText,
      );
      return Right(result);
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        try {
          final fallback = await mockDataSource.rehydrate(
            vaultToken: vaultToken,
            protectedText: protectedText,
          );
          return Right(fallback);
        } on AppException catch (mockErr) {
          return Left(_mapExceptionToFailure(mockErr));
        }
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, bool>> purgeVault({required String vaultToken}) async {
    if (apiMode == ApiMode.offline || vaultToken.startsWith('vlt-local-')) {
      final purged = await localEngineDataSource.purgeVault(
        vaultToken: vaultToken,
      );
      return Right(purged);
    }

    if (apiMode == ApiMode.mock || vaultToken.contains('demo')) {
      final purged = await mockDataSource.purgeVault(vaultToken: vaultToken);
      return Right(purged);
    }

    try {
      final purged = await remoteDataSource.purgeVault(vaultToken: vaultToken);
      return Right(purged);
    } on NetworkException catch (e) {
      if (apiMode == ApiMode.hybrid) {
        final purged = await mockDataSource.purgeVault(vaultToken: vaultToken);
        return Right(purged);
      }
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  Failure _mapExceptionToFailure(AppException e) {
    if (e is ScannedPdfException) return ScannedPdfFailure(e.message);
    if (e is InstitutionSuspendedException) {
      return InstitutionSuspendedFailure(e.message);
    }
    if (e is GatewayDisabledException) return GatewayDisabledFailure(e.message);
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is FileTooLargeException) return ValidationFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    return ServerFailure(e.message);
  }
}
