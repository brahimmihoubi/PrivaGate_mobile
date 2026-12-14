import 'package:himayagate_mobile/features/governance/domain/entities/institution.dart';

class InstitutionModel extends Institution {
  const InstitutionModel({
    required super.id,
    required super.name,
    required super.code,
    required super.status,
    required super.ipRange,
    required super.reqToday,
    required super.dailyQuota,
    required super.defaultMode,
  });

  factory InstitutionModel.fromJson(Map<String, dynamic> json) {
    return InstitutionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Institution',
      code: (json['code'] as String?) ?? 'BANK-DZ',
      status: (json['status'] as String?) ?? 'active',
      ipRange: (json['ip_range'] as String?) ?? '41.111.18.0/24',
      reqToday: (json['req_today'] as num?)?.toInt() ?? 0,
      dailyQuota: (json['daily_quota'] as num?)?.toInt() ?? 10000,
      defaultMode: (json['default_mode'] as String?) ?? 'balanced',
    );
  }
}
