import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/core/error/failures.dart';

/// Base contract for Clean Architecture Domain UseCases.
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
