import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/domain/repositories/protection_repository.dart';

class ProtectTextUseCase implements UseCase<ProtectionResult, ProtectTextParams> {
  final ProtectionRepository repository;

  const ProtectTextUseCase(this.repository);

  @override
  Future<Either<Failure, ProtectionResult>> call(ProtectTextParams params) {
    return repository.protectText(
      text: params.text,
      mode: params.mode,
      docCategory: params.docCategory,
    );
  }
}

class ProtectTextParams extends Equatable {
  final String text;
  final ProtectionMode mode;
  final String docCategory;

  const ProtectTextParams({
    required this.text,
    required this.mode,
    this.docCategory = 'text',
  });

  @override
  List<Object?> get props => [text, mode, docCategory];
}
