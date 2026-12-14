import 'package:dartz/dartz.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

abstract class ProtectionRepository {
  Future<Either<Failure, ProtectionResult>> protectText({
    required String text,
    required ProtectionMode mode,
    String docCategory = 'text',
  });

  Future<Either<Failure, ProtectionResult>> protectFile({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
    required ProtectionMode mode,
  });

  Future<Either<Failure, RehydrateResult>> rehydrate({
    required String vaultToken,
    required String protectedText,
  });

  Future<Either<Failure, bool>> purgeVault({
    required String vaultToken,
  });
}
