import 'package:equatable/equatable.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

abstract class ProtectionEvent extends Equatable {
  const ProtectionEvent();

  @override
  List<Object?> get props => [];
}

class ProtectionModeChanged extends ProtectionEvent {
  final ProtectionMode mode;

  const ProtectionModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}

class ProtectionTextSubmitted extends ProtectionEvent {
  final String text;
  final String docCategory;

  const ProtectionTextSubmitted({
    required this.text,
    this.docCategory = 'text',
  });

  @override
  String toString() =>
      'ProtectionTextSubmitted(chars: ${text.length}, category: $docCategory)';

  @override
  List<Object?> get props => [text, docCategory];
}

class ProtectionFileSubmitted extends ProtectionEvent {
  final String filePath;
  final String fileName;
  final int fileSizeBytes;

  const ProtectionFileSubmitted({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
  });

  @override
  List<Object?> get props => [filePath, fileName, fileSizeBytes];
}

class ProtectionRehydrateRequested extends ProtectionEvent {
  const ProtectionRehydrateRequested();
}

class ProtectionPurgeVaultRequested extends ProtectionEvent {
  const ProtectionPurgeVaultRequested();
}

class ProtectionPurgeSpecificVaultRequested extends ProtectionEvent {
  final String vaultToken;

  const ProtectionPurgeSpecificVaultRequested(this.vaultToken);

  @override
  List<Object?> get props => [vaultToken];
}

class ProtectionPurgeAllVaultsRequested extends ProtectionEvent {
  const ProtectionPurgeAllVaultsRequested();
}

class ProtectionStrictPreviewToggled extends ProtectionEvent {
  final bool showStrictPreview;

  const ProtectionStrictPreviewToggled(this.showStrictPreview);

  @override
  List<Object?> get props => [showStrictPreview];
}

class ProtectionResetRequested extends ProtectionEvent {
  const ProtectionResetRequested();
}

/// Syncs a completed protection result from [ShieldFlowBloc] into
/// [ProtectionBloc] so Vault sessions, Drawer badge, and Home KPIs update.
class ProtectionResultRecorded extends ProtectionEvent {
  final ProtectionResult result;
  final String? originalText;

  const ProtectionResultRecorded({
    required this.result,
    this.originalText,
  });

  @override
  List<Object?> get props => [result, originalText];
}
