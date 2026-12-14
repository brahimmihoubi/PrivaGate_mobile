import 'package:equatable/equatable.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Metadata-only representation of an active ephemeral RAM vault session.
///
/// Zero-PII Policy: stores only token metadata, filename label, entity counts,
/// and TTL timestamps — never raw text or placeholder mappings.
class VaultSession extends Equatable {
  final String vaultToken;
  final String requestId;
  final String documentName;
  final int entityCount;
  final ProtectionMode mode;
  final DataSourceType source;
  final DateTime createdAt;
  final DateTime expiresAt;

  const VaultSession({
    required this.vaultToken,
    required this.requestId,
    required this.documentName,
    required this.entityCount,
    required this.mode,
    required this.source,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Safe prefix preview for UI display (e.g. `vlt-7c2b...`).
  String get tokenPreview => vaultToken.length > 12
      ? '${vaultToken.substring(0, 12)}…'
      : vaultToken;

  Duration remainingAt(DateTime now) {
    final diff = expiresAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  double progressAt(DateTime now) {
    final total = expiresAt.difference(createdAt).inSeconds;
    if (total <= 0) return 0;
    return (remainingAt(now).inSeconds / total).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        vaultToken,
        requestId,
        documentName,
        entityCount,
        mode,
        source,
        createdAt,
        expiresAt,
      ];
}
