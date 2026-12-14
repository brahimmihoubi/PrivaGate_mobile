import 'package:himayagate_mobile/features/protection/domain/entities/detected_span.dart';

class DetectedSpanModel extends DetectedSpan {
  const DetectedSpanModel({
    required super.start,
    required super.end,
    required super.type,
    required super.placeholder,
    super.checksumValid,
  });

  factory DetectedSpanModel.fromJson(Map<String, dynamic> json) {
    return DetectedSpanModel(
      start: (json['start'] as num?)?.toInt() ?? 0,
      end: (json['end'] as num?)?.toInt() ?? 0,
      type: (json['type'] as String?) ?? 'UNKNOWN',
      placeholder: (json['placeholder'] as String?) ?? '[MASKED]',
      checksumValid: json['checksum_valid'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'start': start,
        'end': end,
        'type': type,
        'placeholder': placeholder,
        'checksum_valid': checksumValid,
      };
}
