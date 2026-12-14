import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';
import 'package:himayagate_mobile/core/usecases/usecase.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/domain/repositories/protection_repository.dart';

class RehydrateVaultUseCase
    implements UseCase<RehydrateResult, RehydrateVaultParams> {
  final ProtectionRepository repository;

  const RehydrateVaultUseCase(this.repository);

  @override
  Future<Either<Failure, RehydrateResult>> call(RehydrateVaultParams params) {
    return repository.rehydrate(
      vaultToken: params.vaultToken,
      protectedText: params.protectedText,
    );
  }
}

class RehydrateVaultParams extends Equatable {
  final String vaultToken;
  final String protectedText;

  const RehydrateVaultParams({
    required this.vaultToken,
    required this.protectedText,
  });

  @override
  List<Object?> get props => [vaultToken, protectedText];
}

class PurgeVaultUseCase implements UseCase<bool, String> {
  final ProtectionRepository repository;

  const PurgeVaultUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String vaultToken) {
    return repository.purgeVault(vaultToken: vaultToken);
  }
}
