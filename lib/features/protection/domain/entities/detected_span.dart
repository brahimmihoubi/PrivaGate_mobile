import 'package:equatable/equatable.dart';

/// Represents a single detected Algerian PII / financial entity span.
class DetectedSpan extends Equatable {
  final int start;
  final int end;
  final String type;
  final String placeholder;
  final bool? checksumValid;

  const DetectedSpan({
    required this.start,
    required this.end,
    required this.type,
    required this.placeholder,
    this.checksumValid,
  });

  @override
  List<Object?> get props => [start, end, type, placeholder, checksumValid];
}
