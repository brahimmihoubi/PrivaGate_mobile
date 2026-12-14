import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/domain/repositories/protection_repository.dart';

class ProtectFileUseCase implements UseCase<ProtectionResult, ProtectFileParams> {
  final ProtectionRepository repository;

  const ProtectFileUseCase(this.repository);

  @override
  Future<Either<Failure, ProtectionResult>> call(ProtectFileParams params) {
    return repository.protectFile(
      filePath: params.filePath,
      fileName: params.fileName,
      fileSizeBytes: params.fileSizeBytes,
      mode: params.mode,
    );
  }
}

class ProtectFileParams extends Equatable {
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final ProtectionMode mode;

  const ProtectFileParams({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.mode,
  });

  @override
  List<Object?> get props => [filePath, fileName, fileSizeBytes, mode];
}
