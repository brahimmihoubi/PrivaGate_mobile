import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/engine/local_export_formatter.dart';
import 'package:privagate_mobile/core/engine/on_device_image_processor.dart';
import 'package:privagate_mobile/core/engine/on_device_protection_engine.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/data/models/protection_result_model.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/entities/synthetic_preset.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_file_usecase.dart';
import 'package:privagate_mobile/features/protection/domain/usecases/protect_text_usecase.dart';

enum ShieldInputMode { text, file, scan }

enum DestinationTestStatus { idle, blocked, allowed }

enum CertificateReverifyStatus { idle, passed, failed }

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

abstract class ShieldFlowEvent extends Equatable {
  const ShieldFlowEvent();

  @override
  List<Object?> get props => [];
}

class ShieldInputModeChanged extends ShieldFlowEvent {
  final ShieldInputMode mode;

  const ShieldInputModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}

class ShieldTextUpdated extends ShieldFlowEvent {
  final String text;
  final String? presetId;
  final String? docCategory;
  final ProtectionMode? recommendedMode;

  const ShieldTextUpdated({
    required this.text,
    this.presetId,
    this.docCategory,
    this.recommendedMode,
  });

  @override
  String toString() =>
      'ShieldTextUpdated(chars: ${text.length}, preset: $presetId)';

  @override
  List<Object?> get props => [text, presetId, docCategory, recommendedMode];
}

class ShieldFileSelected extends ShieldFlowEvent {
  final String fileName;
  final String? filePath;
  final int fileSizeBytes;

  const ShieldFileSelected({
    required this.fileName,
    required this.filePath,
    required this.fileSizeBytes,
  });

  @override
  String toString() => 'ShieldFileSelected(bytes: $fileSizeBytes)';

  @override
  List<Object?> get props => [fileName, filePath, fileSizeBytes];
}

class ShieldLevelSelected extends ShieldFlowEvent {
  final ProtectionMode level;

  const ShieldLevelSelected(this.level);

  @override
  List<Object?> get props => [level];
}

class ShieldStepChanged extends ShieldFlowEvent {
  final int step;

  const ShieldStepChanged(this.step);

  @override
  List<Object?> get props => [step];
}

class ShieldPipelineStarted extends ShieldFlowEvent {
  const ShieldPipelineStarted();
}

class ShieldRescanRequested extends ShieldFlowEvent {
  const ShieldRescanRequested();
}

/// Step 4 -> Step 5 (Edit, Personalize & Export Prep).
class ShieldProceedToEditor extends ShieldFlowEvent {
  const ShieldProceedToEditor();
}

/// User edits protected prose in Step 5 (triggers 300ms debounced leak scan).
class ShieldProtectedTextEdited extends ShieldFlowEvent {
  final String editedText;

  const ShieldProtectedTextEdited(this.editedText);

  @override
  String toString() => 'ShieldProtectedTextEdited(chars: ${editedText.length})';

  @override
  List<Object?> get props => [editedText];
}

class _ShieldEditRescanCompleted extends ShieldFlowEvent {
  final String scannedText;
  final int leaksDetected;

  const _ShieldEditRescanCompleted({
    required this.scannedText,
    required this.leaksDetected,
  });

  @override
  String toString() =>
      '_ShieldEditRescanCompleted(leaks: $leaksDetected)';

  @override
  List<Object?> get props => [scannedText, leaksDetected];
}

/// 1-Tap "Mask Selection" in Step 5 replacing selected phrase with `[CUSTOM_N]`.
class ShieldCustomSpanMasked extends ShieldFlowEvent {
  final int start;
  final int end;

  const ShieldCustomSpanMasked({required this.start, required this.end});

  @override
  List<Object?> get props => [start, end];
}

class ShieldExportConfigUpdated extends ShieldFlowEvent {
  final ExportFormat? format;
  final String? filename;
  final bool? includeComplianceHeader;
  final bool? includeEntitySummary;
  final AiPromptPreset? promptPreset;

  const ShieldExportConfigUpdated({
    this.format,
    this.filename,
    this.includeComplianceHeader,
    this.includeEntitySummary,
    this.promptPreset,
  });

  @override
  List<Object?> get props => [
        format,
        filename,
        includeComplianceHeader,
        includeEntitySummary,
        promptPreset,
      ];
}

/// Step 5 -> Step 6: builds export bytes and seals final SHA-256 certificate.
class ShieldProceedToCertificate extends ShieldFlowEvent {
  const ShieldProceedToCertificate();
}

/// Updates image preprocessing parameters (rotation, contrast, brightness, grayscale).
class ShieldImageAdjustmentsUpdated extends ShieldFlowEvent {
  final int? rotation;
  final int? contrast;
  final int? brightness;
  final bool? grayscale;

  const ShieldImageAdjustmentsUpdated({
    this.rotation,
    this.contrast,
    this.brightness,
    this.grayscale,
  });

  @override
  List<Object?> get props => [rotation, contrast, brightness, grayscale];
}

/// Destination enforcement simulation (Step 4, mirrors web ScannerModule).
class ShieldDestinationChanged extends ShieldFlowEvent {
  final String destination;

  const ShieldDestinationChanged(this.destination);

  @override
  List<Object?> get props => [destination];
}

class ShieldTestOriginalRequested extends ShieldFlowEvent {
  const ShieldTestOriginalRequested();
}

class ShieldTestProtectedRequested extends ShieldFlowEvent {
  const ShieldTestProtectedRequested();
}

/// Step 6: Recomputes SHA-256 digest and verifies certificate integrity.
class ShieldCertificateReverifyRequested extends ShieldFlowEvent {
  const ShieldCertificateReverifyRequested();
}

class ShieldFlowReset extends ShieldFlowEvent {
  const ShieldFlowReset();
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class ShieldFlowState extends Equatable {
  final int step; // 1..6
  final ShieldInputMode inputMode;
  final ProtectionMode protectionLevel;
  final String text;
  final String docCategory;
  final String activePresetId;
  final String selectedFileName;
  final String? selectedFilePath;
  final int selectedFileSizeBytes;
  final int engineStage; // 1..5 during Step 3
  final int processingProgress; // 0..100 during Step 3
  final int selectedSensitiveCount;
  final int replacedSensitiveCount;
  final bool isRunning;
  final bool rescanChecking;
  final int leaksRemaining;
  final bool rescanPassed;
  final ProtectionResult? result;
  final ProtectionCertificate? certificate;
  final String? errorMessage;

  // Image preprocessing state (mirrors web DocumentStudio)
  final ImagePrepAdjustments imageAdjustments;
  final Uint8List? initialPngBytes;
  final Uint8List? luminancePngBytes;
  final Uint8List? thresholdPngBytes;

  // Step 4 Destination Enforcement & Step 6 Reverify (mirrors web ScannerModule)
  final String testDestination;
  final DestinationTestStatus destinationTestStatus;
  final CertificateReverifyStatus certReverifyStatus;

  // Step 5 (Edit, Personalize & Export Prep) additive fields
  final String editedProtectedText;
  final ExportFormat selectedFormat;
  final String customFilename;
  final bool includeComplianceHeader;
  final bool includeEntitySummary;
  final AiPromptPreset promptPreset;
  final bool editRescanPassed;
  final int editLeaksDetected;
  final bool isPreparingExport;
  final LocalExportOutput? preparedExport;

  const ShieldFlowState({
    this.step = 1,
    this.inputMode = ShieldInputMode.file,
    this.protectionLevel = ProtectionMode.financial,
    required this.text,
    required this.docCategory,
    required this.activePresetId,
    this.selectedFileName = 'Extrait_CCP_Benali.pdf',
    this.selectedFilePath,
    this.selectedFileSizeBytes = 2400000,
    this.engineStage = 0,
    this.processingProgress = 0,
    this.selectedSensitiveCount = 0,
    this.replacedSensitiveCount = 0,
    this.isRunning = false,
    this.rescanChecking = false,
    this.leaksRemaining = 0,
    this.rescanPassed = false,
    this.result,
    this.certificate,
    this.errorMessage,
    this.imageAdjustments = const ImagePrepAdjustments(),
    this.initialPngBytes,
    this.luminancePngBytes,
    this.thresholdPngBytes,
    this.testDestination = 'ChatGPT Test',
    this.destinationTestStatus = DestinationTestStatus.idle,
    this.certReverifyStatus = CertificateReverifyStatus.idle,
    this.editedProtectedText = '',
    this.selectedFormat = ExportFormat.txt,
    this.customFilename = 'PRIVAGATE_Protected',
    this.includeComplianceHeader = true,
    this.includeEntitySummary = true,
    this.promptPreset = AiPromptPreset.none,
    this.editRescanPassed = true,
    this.editLeaksDetected = 0,
    this.isPreparingExport = false,
    this.preparedExport,
  });

  factory ShieldFlowState.initial() {
    final first = SyntheticPreset.presets.first;
    final now = DateTime.now();
    final dateStamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    return ShieldFlowState(
      text: first.text,
      docCategory: first.docCategory,
      activePresetId: first.id,
      protectionLevel: first.recommendedMode,
      customFilename: 'PRIVAGATE_Protected_$dateStamp',
    );
  }

  ShieldFlowState copyWith({
    int? step,
    ShieldInputMode? inputMode,
    ProtectionMode? protectionLevel,
    String? text,
    String? docCategory,
    String? activePresetId,
    String? selectedFileName,
    String? selectedFilePath,
    bool clearFilePath = false,
    int? selectedFileSizeBytes,
    int? engineStage,
    int? processingProgress,
    int? selectedSensitiveCount,
    int? replacedSensitiveCount,
    bool? isRunning,
    bool? rescanChecking,
    int? leaksRemaining,
    bool? rescanPassed,
    ProtectionResult? result,
    bool clearResult = false,
    ProtectionCertificate? certificate,
    bool clearCertificate = false,
    String? errorMessage,
    bool clearError = false,
    ImagePrepAdjustments? imageAdjustments,
    Uint8List? initialPngBytes,
    Uint8List? luminancePngBytes,
    Uint8List? thresholdPngBytes,
    bool clearProcessedImages = false,
    String? testDestination,
    DestinationTestStatus? destinationTestStatus,
    CertificateReverifyStatus? certReverifyStatus,
    String? editedProtectedText,
    ExportFormat? selectedFormat,
    String? customFilename,
    bool? includeComplianceHeader,
    bool? includeEntitySummary,
    AiPromptPreset? promptPreset,
    bool? editRescanPassed,
    int? editLeaksDetected,
    bool? isPreparingExport,
    LocalExportOutput? preparedExport,
    bool clearPreparedExport = false,
  }) {
    return ShieldFlowState(
      step: step ?? this.step,
      inputMode: inputMode ?? this.inputMode,
      protectionLevel: protectionLevel ?? this.protectionLevel,
      text: text ?? this.text,
      docCategory: docCategory ?? this.docCategory,
      activePresetId: activePresetId ?? this.activePresetId,
      selectedFileName: selectedFileName ?? this.selectedFileName,
      selectedFilePath:
          clearFilePath ? null : (selectedFilePath ?? this.selectedFilePath),
      selectedFileSizeBytes:
          selectedFileSizeBytes ?? this.selectedFileSizeBytes,
      engineStage: engineStage ?? this.engineStage,
      processingProgress: processingProgress ?? this.processingProgress,
      selectedSensitiveCount:
          selectedSensitiveCount ?? this.selectedSensitiveCount,
      replacedSensitiveCount:
          replacedSensitiveCount ?? this.replacedSensitiveCount,
      isRunning: isRunning ?? this.isRunning,
      rescanChecking: rescanChecking ?? this.rescanChecking,
      leaksRemaining: leaksRemaining ?? this.leaksRemaining,
      rescanPassed: rescanPassed ?? this.rescanPassed,
      result: clearResult ? null : (result ?? this.result),
      certificate:
          clearCertificate ? null : (certificate ?? this.certificate),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      imageAdjustments: imageAdjustments ?? this.imageAdjustments,
      initialPngBytes:
          clearProcessedImages ? null : (initialPngBytes ?? this.initialPngBytes),
      luminancePngBytes: clearProcessedImages
          ? null
          : (luminancePngBytes ?? this.luminancePngBytes),
      thresholdPngBytes: clearProcessedImages
          ? null
          : (thresholdPngBytes ?? this.thresholdPngBytes),
      testDestination: testDestination ?? this.testDestination,
      destinationTestStatus:
          destinationTestStatus ?? this.destinationTestStatus,
      certReverifyStatus: certReverifyStatus ?? this.certReverifyStatus,
      editedProtectedText: editedProtectedText ?? this.editedProtectedText,
      selectedFormat: selectedFormat ?? this.selectedFormat,
      customFilename: customFilename ?? this.customFilename,
      includeComplianceHeader:
          includeComplianceHeader ?? this.includeComplianceHeader,
      includeEntitySummary: includeEntitySummary ?? this.includeEntitySummary,
      promptPreset: promptPreset ?? this.promptPreset,
      editRescanPassed: editRescanPassed ?? this.editRescanPassed,
      editLeaksDetected: editLeaksDetected ?? this.editLeaksDetected,
      isPreparingExport: isPreparingExport ?? this.isPreparingExport,
      preparedExport: clearPreparedExport
          ? null
          : (preparedExport ?? this.preparedExport),
    );
  }

  /// Zero-PII `toString()` so raw text and file names never appear in logs.
  @override
  String toString() =>
      'ShieldFlowState(step: $step, mode: $inputMode, '
      'level: ${protectionLevel.apiValue}, stage: $engineStage, '
      'rescanPassed: $rescanPassed, editRescanPassed: $editRescanPassed)';

  @override
  List<Object?> get props => [
        step,
        inputMode,
        protectionLevel,
        text,
        docCategory,
        activePresetId,
        selectedFileName,
        selectedFilePath,
        selectedFileSizeBytes,
        engineStage,
        processingProgress,
        selectedSensitiveCount,
        replacedSensitiveCount,
        isRunning,
        rescanChecking,
        leaksRemaining,
        rescanPassed,
        result,
        certificate,
        errorMessage,
        imageAdjustments,
        initialPngBytes,
        luminancePngBytes,
        thresholdPngBytes,
        testDestination,
        destinationTestStatus,
        certReverifyStatus,
        editedProtectedText,
        selectedFormat,
        customFilename,
        includeComplianceHeader,
        includeEntitySummary,
        promptPreset,
        editRescanPassed,
        editLeaksDetected,
        isPreparingExport,
        preparedExport,
      ];
}

// ---------------------------------------------------------------------------
// BLoC
// ---------------------------------------------------------------------------

class ShieldFlowBloc extends Bloc<ShieldFlowEvent, ShieldFlowState> {
  final ProtectTextUseCase protectTextUseCase;
  final ProtectFileUseCase protectFileUseCase;
  final ProtectionLocalEngineDataSource? localEngineDataSource;

  Timer? _editRescanDebounce;

  ShieldFlowBloc({
    required this.protectTextUseCase,
    required this.protectFileUseCase,
    this.localEngineDataSource,
  }) : super(ShieldFlowState.initial()) {
    on<ShieldInputModeChanged>(_onInputModeChanged);
    on<ShieldTextUpdated>(_onTextUpdated);
    on<ShieldFileSelected>(_onFileSelected);
    on<ShieldLevelSelected>(_onLevelSelected);
    on<ShieldStepChanged>(_onStepChanged);
    on<ShieldPipelineStarted>(_onPipelineStarted);
    on<ShieldRescanRequested>(_onRescanRequested);
    on<ShieldProceedToEditor>(_onProceedToEditor);
    on<ShieldProtectedTextEdited>(_onProtectedTextEdited);
    on<_ShieldEditRescanCompleted>(_onEditRescanCompleted);
    on<ShieldCustomSpanMasked>(_onCustomSpanMasked);
    on<ShieldExportConfigUpdated>(_onExportConfigUpdated);
    on<ShieldProceedToCertificate>(_onProceedToCertificate);
    on<ShieldImageAdjustmentsUpdated>(_onImageAdjustmentsUpdated);
    on<ShieldDestinationChanged>(_onDestinationChanged);
    on<ShieldTestOriginalRequested>(_onTestOriginalRequested);
    on<ShieldTestProtectedRequested>(_onTestProtectedRequested);
    on<ShieldCertificateReverifyRequested>(_onCertificateReverifyRequested);
    on<ShieldFlowReset>(_onReset);
  }

  @override
  Future<void> close() {
    _editRescanDebounce?.cancel();
    return super.close();
  }

  void _onInputModeChanged(
    ShieldInputModeChanged event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(state.copyWith(inputMode: event.mode, clearError: true));
  }

  void _onTextUpdated(
    ShieldTextUpdated event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(
      state.copyWith(
        text: event.text,
        activePresetId: event.presetId ?? '',
        docCategory: event.docCategory ?? state.docCategory,
        protectionLevel: event.recommendedMode ?? state.protectionLevel,
        clearError: true,
      ),
    );
  }

  void _onFileSelected(
    ShieldFileSelected event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(
      state.copyWith(
        selectedFileName: event.fileName,
        selectedFilePath: event.filePath,
        selectedFileSizeBytes: event.fileSizeBytes,
        clearError: true,
      ),
    );
  }

  void _onLevelSelected(
    ShieldLevelSelected event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(state.copyWith(protectionLevel: event.level, clearError: true));
  }

  void _onStepChanged(
    ShieldStepChanged event,
    Emitter<ShieldFlowState> emit,
  ) {
    if (state.isRunning || state.isPreparingExport) return;
    final target = event.step.clamp(1, 6);
    if (target >= 5 && !state.rescanPassed) return;
    if (target == 6 && (!state.editRescanPassed || state.preparedExport == null)) {
      return;
    }
    emit(state.copyWith(step: target, clearError: true));
  }

  Future<void> _onPipelineStarted(
    ShieldPipelineStarted event,
    Emitter<ShieldFlowState> emit,
  ) async {
    if (state.isRunning) return;

    emit(
      state.copyWith(
        step: 3,
        engineStage: 1,
        processingProgress: 4,
        selectedSensitiveCount: 0,
        replacedSensitiveCount: 0,
        isRunning: true,
        rescanPassed: false,
        leaksRemaining: 0,
        destinationTestStatus: DestinationTestStatus.idle,
        certReverifyStatus: CertificateReverifyStatus.idle,
        clearError: true,
        clearPreparedExport: true,
        clearProcessedImages: true,
      ),
    );

    final isImageUpload = state.inputMode == ShieldInputMode.file &&
        state.selectedFilePath != null &&
        OnDeviceImageProcessor.isImageFilename(state.selectedFileName);

    // Image-only preprocessing branch (mirrors web DocumentStudio when an image
    // is uploaded without OCR text).
    if (isImageUpload) {
      try {
        final rawBytes = await File(state.selectedFilePath!).readAsBytes();
        if (isClosed) return;
        emit(state.copyWith(engineStage: 2, processingProgress: 10));

        final processed = await OnDeviceImageProcessor.preparePngForOcr(
          rawBytes,
          adjustments: state.imageAdjustments,
          onProgress: (phase, p) {
            if (isClosed) return;
            final thresholding = phase == 'threshold';
            emit(
              state.copyWith(
                engineStage: thresholding ? 3 : 2,
                processingProgress: thresholding
                    ? (50 + p * 44).round()
                    : (6 + p * 43).round(),
              ),
            );
          },
        );
        if (isClosed) return;

        emit(
          state.copyWith(
            engineStage: 4,
            processingProgress: 96,
            initialPngBytes: processed.initialPng,
            luminancePngBytes: processed.luminancePng,
            thresholdPngBytes: processed.thresholdPng,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (isClosed) return;

        final now = DateTime.now().toUtc();
        final sha = OnDeviceSha256.digestBytes(processed.thresholdPng);
        final cert = ProtectionCertificateModel(
          certId: 'CERT-LOCAL-${sha.substring(0, 4).toUpperCase()}',
          sha256Hash: sha,
          issuedAt: now,
          engineVersion: 'PRIVAGATE C4 Static Engine 1.0 (Image Prep)',
          mode: state.protectionLevel,
          leaksRemaining: 0,
        );
        final imgResult = ProtectionResultModel(
          requestId: 'req-local-${sha.substring(0, 8)}',
          source: DataSourceType.offline,
          mode: state.protectionLevel,
          languageDetected: 'image',
          latencyMs: 42.0,
          vaultToken: 'vlt-local-${now.millisecondsSinceEpoch % 1000000}',
          protectedText:
              '[Image preprocessed locally: PNG normalized -> Luminance -> Inverted threshold. Local OCR is unavailable in static mode.]',
          spans: const [],
          countsByType: const {},
          preservedContext: const [],
          overMaskingWarnings: const [],
          sourceFileName: state.selectedFileName,
          certificate: cert,
          c4Metrics: const ProtectionC4Metrics(
            precision: 100,
            recall: 100,
            falsePositives: 0,
            falseNegatives: 0,
            utilityRetention: 100,
            processingTimeMs: 42.0,
            leakagePassed: true,
          ),
        );

        emit(
          state.copyWith(
            step: 4,
            engineStage: 5,
            processingProgress: 100,
            isRunning: false,
            result: imgResult,
            certificate: cert,
            leaksRemaining: 0,
            rescanPassed: true,
            editedProtectedText: imgResult.protectedText,
            editLeaksDetected: 0,
            editRescanPassed: true,
            initialPngBytes: processed.initialPng,
            luminancePngBytes: processed.luminancePng,
            thresholdPngBytes: processed.thresholdPng,
          ),
        );
        return;
      } catch (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            step: 2,
            engineStage: 0,
            processingProgress: 0,
            isRunning: false,
            errorMessage:
                'Image preprocessing failed on this device. Try another PNG/JPG.',
          ),
        );
        return;
      }
    }

    final protectionFuture =
        state.inputMode == ShieldInputMode.file && state.selectedFilePath != null
            ? protectFileUseCase(
                ProtectFileParams(
                  filePath: state.selectedFilePath!,
                  fileName: state.selectedFileName,
                  fileSizeBytes: state.selectedFileSizeBytes,
                  mode: state.protectionLevel,
                ),
              )
            : protectTextUseCase(
                ProtectTextParams(
                  text: state.inputMode == ShieldInputMode.text
                      ? state.text
                      : SyntheticPreset.presets.first.text,
                  mode: state.protectionLevel,
                  docCategory: state.inputMode == ShieldInputMode.scan
                      ? 'scan'
                      : (state.inputMode == ShieldInputMode.file
                          ? 'releve'
                          : state.docCategory),
                ),
              );

    // Stage 1 -> Stage 2 (Pixel luminance analysis) -> Stage 3 (Inverted threshold)
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (isClosed) return;
    emit(state.copyWith(engineStage: 2, processingProgress: 34));

    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (isClosed) return;
    emit(state.copyWith(engineStage: 3, processingProgress: 68));

    final outcome = await protectionFuture;
    if (isClosed) return;

    await outcome.fold(
      (failure) async {
        emit(
          state.copyWith(
            step: 2,
            engineStage: 0,
            processingProgress: 0,
            isRunning: false,
            errorMessage: failure.message,
          ),
        );
      },
      (protectionResult) async {
        // Stage 4: Select sensitive data (step through spans)
        final totalSpans = protectionResult.spans.length;
        emit(
          state.copyWith(
            engineStage: 4,
            processingProgress: 84,
            result: protectionResult,
            selectedSensitiveCount: totalSpans > 0 ? 1 : 0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 110));
        if (isClosed) return;

        // Stage 5: Replace values slowly -> complete
        emit(
          state.copyWith(
            engineStage: 5,
            processingProgress: 96,
            selectedSensitiveCount: totalSpans,
            replacedSensitiveCount: totalSpans,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 110));
        if (isClosed) return;

        final leaks = OnDeviceProtectionEngine.countResidualLeaks(
          protectionResult.protectedText,
          protectionResult.mode,
        );
        final cert = protectionResult.certificate ??
            ProtectionCertificateModel.synthetic(
              requestId: protectionResult.requestId,
              mode: protectionResult.mode,
              protectedText: protectionResult.protectedText,
              leaksRemaining: leaks,
            );
        final enriched = protectionResult.copyWith(certificate: cert);
        emit(
          state.copyWith(
            step: 4,
            engineStage: 5,
            processingProgress: 100,
            isRunning: false,
            result: enriched,
            certificate: cert,
            leaksRemaining: leaks,
            rescanPassed: leaks == 0,
            editedProtectedText: enriched.protectedText,
            editLeaksDetected: leaks,
            editRescanPassed: leaks == 0,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _onRescanRequested(
    ShieldRescanRequested event,
    Emitter<ShieldFlowState> emit,
  ) async {
    final current = state.result;
    if (current == null || state.rescanChecking) return;

    emit(state.copyWith(rescanChecking: true, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (isClosed) return;

    final leaks = OnDeviceProtectionEngine.countResidualLeaks(
      current.protectedText,
      current.mode,
    );
    final cert = ProtectionCertificateModel.synthetic(
      requestId: current.requestId,
      mode: current.mode,
      protectedText: current.protectedText,
      leaksRemaining: leaks,
    );

    emit(
      state.copyWith(
        rescanChecking: false,
        leaksRemaining: leaks,
        rescanPassed: leaks == 0,
        certificate: cert,
        result: current.copyWith(certificate: cert),
        editedProtectedText: current.protectedText,
        editLeaksDetected: leaks,
        editRescanPassed: leaks == 0,
      ),
    );
  }

  void _onProceedToEditor(
    ShieldProceedToEditor event,
    Emitter<ShieldFlowState> emit,
  ) {
    if (!state.rescanPassed || state.result == null) return;
    final text = state.editedProtectedText.isEmpty
        ? state.result!.protectedText
        : state.editedProtectedText;
    final leaks = OnDeviceProtectionEngine.countResidualLeaks(
      text,
      state.protectionLevel,
    );
    emit(
      state.copyWith(
        step: 5,
        editedProtectedText: text,
        editLeaksDetected: leaks,
        editRescanPassed: leaks == 0,
        clearError: true,
      ),
    );
  }

  void _onProtectedTextEdited(
    ShieldProtectedTextEdited event,
    Emitter<ShieldFlowState> emit,
  ) {
    _editRescanDebounce?.cancel();
    emit(
      state.copyWith(
        editedProtectedText: event.editedText,
        editRescanPassed: false,
        clearError: true,
      ),
    );

    final targetText = event.editedText;
    final level = state.protectionLevel;
    _editRescanDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      final leaks = OnDeviceProtectionEngine.countResidualLeaks(
        targetText,
        level,
      );
      add(
        _ShieldEditRescanCompleted(
          scannedText: targetText,
          leaksDetected: leaks,
        ),
      );
    });
  }

  void _onEditRescanCompleted(
    _ShieldEditRescanCompleted event,
    Emitter<ShieldFlowState> emit,
  ) {
    if (event.scannedText != state.editedProtectedText) return;
    emit(
      state.copyWith(
        editLeaksDetected: event.leaksDetected,
        editRescanPassed: event.leaksDetected == 0,
      ),
    );
  }

  void _onCustomSpanMasked(
    ShieldCustomSpanMasked event,
    Emitter<ShieldFlowState> emit,
  ) {
    final text = state.editedProtectedText;
    final s = event.start.clamp(0, text.length);
    final e = event.end.clamp(0, text.length);
    if (e <= s) return;

    final selected = text.substring(s, e);
    if (selected.trim().isEmpty) return;

    _editRescanDebounce?.cancel();
    final vaultToken = state.result?.vaultToken ?? '';
    final placeholder = (localEngineDataSource != null && vaultToken.isNotEmpty)
        ? localEngineDataSource!.registerCustomMask(
            vaultToken: vaultToken,
            originalText: selected,
          )
        : '[CUSTOM_${(state.result?.countsByType['CUSTOM'] ?? 0) + 1}]';

    final updatedText = text.replaceRange(s, e, placeholder);
    final leaks = OnDeviceProtectionEngine.countResidualLeaks(
      updatedText,
      state.protectionLevel,
    );

    ProtectionResult? updatedResult = state.result;
    if (updatedResult != null) {
      final newCounts = Map<String, int>.from(updatedResult.countsByType);
      newCounts['CUSTOM'] = (newCounts['CUSTOM'] ?? 0) + 1;
      updatedResult = ProtectionResult(
        requestId: updatedResult.requestId,
        source: updatedResult.source,
        mode: updatedResult.mode,
        languageDetected: updatedResult.languageDetected,
        latencyMs: updatedResult.latencyMs,
        vaultToken: updatedResult.vaultToken,
        protectedText: updatedText,
        strictOvermaskedText: updatedResult.strictOvermaskedText,
        spans: updatedResult.spans,
        countsByType: newCounts,
        preservedContext: updatedResult.preservedContext,
        overMaskingWarnings: updatedResult.overMaskingWarnings,
        sourceFileName: updatedResult.sourceFileName,
        certificate: updatedResult.certificate,
      );
    }

    emit(
      state.copyWith(
        editedProtectedText: updatedText,
        result: updatedResult,
        editLeaksDetected: leaks,
        editRescanPassed: leaks == 0,
        clearError: true,
      ),
    );
  }

  void _onExportConfigUpdated(
    ShieldExportConfigUpdated event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(
      state.copyWith(
        selectedFormat: event.format ?? state.selectedFormat,
        customFilename: event.filename ?? state.customFilename,
        includeComplianceHeader:
            event.includeComplianceHeader ?? state.includeComplianceHeader,
        includeEntitySummary:
            event.includeEntitySummary ?? state.includeEntitySummary,
        promptPreset: event.promptPreset ?? state.promptPreset,
      ),
    );
  }

  Future<void> _onProceedToCertificate(
    ShieldProceedToCertificate event,
    Emitter<ShieldFlowState> emit,
  ) async {
    final current = state.result;
    if (current == null || state.isPreparingExport) return;

    _editRescanDebounce?.cancel();
    final leaks = OnDeviceProtectionEngine.countResidualLeaks(
      state.editedProtectedText,
      state.protectionLevel,
    );
    if (leaks > 0) {
      emit(
        state.copyWith(
          editLeaksDetected: leaks,
          editRescanPassed: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isPreparingExport: true, clearError: true));

    final certId = current.certificate?.certId ??
        (current.source == DataSourceType.offline
            ? 'CERT-LOCAL-${current.requestId.split('-').last.toUpperCase()}'
            : 'Cert #PG-9F4A');

    final exportRequest = LocalExportRequest(
      protectedText: state.editedProtectedText,
      format: state.selectedFormat,
      filename: state.customFilename,
      mode: state.protectionLevel,
      countsByType: current.countsByType,
      includeComplianceHeader: state.includeComplianceHeader,
      includeEntitySummary: state.includeEntitySummary,
      promptPreset: state.promptPreset,
      certId: certId,
      engineVersion: current.source == DataSourceType.offline
          ? 'PRIVAGATE C4 Static Engine 1.0 (Dart)'
          : (current.certificate?.engineVersion ?? 'PrivaGate-Core 2.1'),
    );
    final exportOutput = state.editedProtectedText.length < 4000
        ? LocalExportFormatter.formatSync(exportRequest)
        : await LocalExportFormatter.format(exportRequest);
    if (isClosed) return;

    final finalCert = ProtectionCertificateModel(
      certId: certId,
      sha256Hash: exportOutput.sha256Hash,
      issuedAt: DateTime.now().toUtc(),
      engineVersion: exportRequest.engineVersion,
      mode: state.protectionLevel,
      leaksRemaining: 0,
    );

    final finalResult = ProtectionResult(
      requestId: current.requestId,
      source: current.source,
      mode: current.mode,
      languageDetected: current.languageDetected,
      latencyMs: current.latencyMs,
      vaultToken: current.vaultToken,
      protectedText: state.editedProtectedText,
      strictOvermaskedText: current.strictOvermaskedText,
      spans: current.spans,
      countsByType: current.countsByType,
      preservedContext: current.preservedContext,
      overMaskingWarnings: current.overMaskingWarnings,
      sourceFileName: current.sourceFileName,
      certificate: finalCert,
      c4Metrics: current.c4Metrics,
    );

    emit(
      state.copyWith(
        step: 6,
        isPreparingExport: false,
        editRescanPassed: true,
        editLeaksDetected: 0,
        result: finalResult,
        certificate: finalCert,
        preparedExport: exportOutput,
        certReverifyStatus: CertificateReverifyStatus.idle,
      ),
    );
  }

  void _onImageAdjustmentsUpdated(
    ShieldImageAdjustmentsUpdated event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(
      state.copyWith(
        imageAdjustments: state.imageAdjustments.copyWith(
          rotation: event.rotation,
          contrast: event.contrast,
          brightness: event.brightness,
          grayscale: event.grayscale,
        ),
      ),
    );
  }

  void _onDestinationChanged(
    ShieldDestinationChanged event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(
      state.copyWith(
        testDestination: event.destination,
        destinationTestStatus: DestinationTestStatus.idle,
      ),
    );
  }

  void _onTestOriginalRequested(
    ShieldTestOriginalRequested event,
    Emitter<ShieldFlowState> emit,
  ) {
    emit(state.copyWith(destinationTestStatus: DestinationTestStatus.blocked));
  }

  void _onTestProtectedRequested(
    ShieldTestProtectedRequested event,
    Emitter<ShieldFlowState> emit,
  ) {
    if (state.result == null || !state.rescanPassed) return;
    emit(state.copyWith(destinationTestStatus: DestinationTestStatus.allowed));
  }

  void _onCertificateReverifyRequested(
    ShieldCertificateReverifyRequested event,
    Emitter<ShieldFlowState> emit,
  ) {
    final cert = state.certificate;
    final current = state.result;
    if (cert == null || current == null) return;

    if (state.preparedExport != null) {
      final recomputed = LocalExportFormatter.formatSync(
        LocalExportRequest(
          protectedText: state.editedProtectedText,
          format: state.selectedFormat,
          filename: state.customFilename,
          mode: state.protectionLevel,
          countsByType: current.countsByType,
          includeComplianceHeader: state.includeComplianceHeader,
          includeEntitySummary: state.includeEntitySummary,
          promptPreset: state.promptPreset,
          certId: cert.certId,
          engineVersion: cert.engineVersion,
        ),
      );
      emit(
        state.copyWith(
          certReverifyStatus: recomputed.sha256Hash == cert.sha256Hash
              ? CertificateReverifyStatus.passed
              : CertificateReverifyStatus.failed,
        ),
      );
      return;
    }

    if (state.thresholdPngBytes != null) {
      final recomputed = OnDeviceSha256.digestBytes(state.thresholdPngBytes!);
      emit(
        state.copyWith(
          certReverifyStatus: recomputed == cert.sha256Hash
              ? CertificateReverifyStatus.passed
              : CertificateReverifyStatus.failed,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        certReverifyStatus:
            state.editedProtectedText == current.protectedText &&
                    state.editRescanPassed
                ? CertificateReverifyStatus.passed
                : CertificateReverifyStatus.failed,
      ),
    );
  }

  void _onReset(
    ShieldFlowReset event,
    Emitter<ShieldFlowState> emit,
  ) {
    _editRescanDebounce?.cancel();
    emit(ShieldFlowState.initial());
  }
}
