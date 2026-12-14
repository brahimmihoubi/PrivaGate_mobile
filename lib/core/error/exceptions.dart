/// Typed exceptions thrown by the Data layer and mapped to [Failure]s in repositories.
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

/// 422 SCANNED_PDF_UNSUPPORTED — image-only PDF with 0 extractable characters.
class ScannedPdfException extends AppException {
  const ScannedPdfException([
    super.message =
        'Scanned image-only PDF detected (0 extractable characters). OCR is planned for Phase 2.',
  ]) : super(statusCode: 422);
}

/// 403 Forbidden — institution suspended by National Oversight Console.
class InstitutionSuspendedException extends AppException {
  const InstitutionSuspendedException([
    super.message =
        'Your institution is currently suspended by the National Oversight Console.',
  ]) : super(statusCode: 403);
}

/// 503 Service Unavailable — global On/Off master kill-switch disabled.
class GatewayDisabledException extends AppException {
  const GatewayDisabledException([
    super.message =
        'HimayaGate global protection gateway is currently disabled by Government Oversight.',
  ]) : super(statusCode: 503);
}

/// 401 Unauthorized — invalid or expired Sanctum Bearer token.
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Session expired or invalid credentials. Please sign in again.',
  ]) : super(statusCode: 401);
}

/// Uploaded file exceeds the 5 MB in-memory extraction limit.
class FileTooLargeException extends AppException {
  const FileTooLargeException([
    super.message = 'Document exceeds the 5 MB in-memory processing limit.',
  ]) : super(statusCode: 413);
}

/// Network unreachable, connection refused, DNS failure, or timeout.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Unable to reach HimayaGate API gateway.',
  ]);
}

/// Generic upstream server or parsing error.
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}
