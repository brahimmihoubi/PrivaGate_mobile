import 'package:equatable/equatable.dart';

/// Typed Domain-layer Failures returned via `Either<Failure, T>`.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class ScannedPdfFailure extends Failure {
  const ScannedPdfFailure([
    super.message =
        'Scanned PDFs without selectable text are not supported yet (OCR is Phase 2).',
  ]) : super(code: 'SCANNED_PDF_UNSUPPORTED');
}

class InstitutionSuspendedFailure extends Failure {
  const InstitutionSuspendedFailure([
    super.message =
        'Access blocked: this institution is suspended in the Government Oversight Console.',
  ]) : super(code: 'INSTITUTION_SUSPENDED');
}

class GatewayDisabledFailure extends Failure {
  const GatewayDisabledFailure([
    super.message =
        'HimayaGate protection is globally turned OFF by the Oversight Console.',
  ]) : super(code: 'GATEWAY_DISABLED');
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Authentication required. Please sign in with your bank account.',
  ]) : super(code: 'UNAUTHORIZED');
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message) : super(code: 'VALIDATION_ERROR');
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Cannot connect to HimayaGate gateway. Check network or switch to Hybrid mode.',
  ]) : super(code: 'NETWORK_ERROR');
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}
