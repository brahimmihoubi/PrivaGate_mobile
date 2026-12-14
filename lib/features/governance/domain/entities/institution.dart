import 'package:equatable/equatable.dart';

class Institution extends Equatable {
  final int id;
  final String name;
  final String code;
  final String status; // 'active' | 'suspended'
  final String ipRange;
  final int reqToday;
  final int dailyQuota;
  final String defaultMode;

  const Institution({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.ipRange,
    required this.reqToday,
    required this.dailyQuota,
    required this.defaultMode,
  });

  bool get isActive => status.toLowerCase() == 'active';

  double get quotaUsage =>
      dailyQuota <= 0 ? 0.0 : (reqToday / dailyQuota).clamp(0.0, 1.0);

  Institution copyWith({String? status}) {
    return Institution(
      id: id,
      name: name,
      code: code,
      status: status ?? this.status,
      ipRange: ipRange,
      reqToday: reqToday,
      dailyQuota: dailyQuota,
      defaultMode: defaultMode,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        status,
        ipRange,
        reqToday,
        dailyQuota,
        defaultMode,
      ];
}
