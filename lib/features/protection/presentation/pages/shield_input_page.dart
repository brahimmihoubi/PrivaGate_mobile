import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/engine/on_device_image_processor.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/domain/entities/synthetic_preset.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/shield_flow_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/mode_segmented_toggle.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/shield_edit_prep_view.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/shield_pipeline_steps.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/shield_scan_laser_frame.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/shield_step_header.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Tab 1 — PRIVAGATE 6-Step Guided Shield Pipeline:
/// 1. Source Input (Text / File / OpenCV Scan)
/// 2. Protection Level (Personal / Financial / Strict + live rule preview)
/// 3. Multi-Layer Engine (4-stage animated pipeline)
/// 4. Review & Re-scan Gate (Raw | Protected | Entities + 0 Leaks Gate)
/// 5. Edit, Personalize & Export Prep (Safe editor, Mask Selection, Format)
/// 6. Certificate & Safe Export (Cert #PG-... / CERT-LOCAL-... + SHA-256)
class ShieldInputPage extends StatefulWidget {
  final AuthUser user;
  final bool showAppBar;
  final ValueNotifier<int>? requestedModeIndex;
  final VoidCallback? onOpenVault;

  const ShieldInputPage({
    super.key,
    required this.user,
    this.showAppBar = true,
    this.requestedModeIndex,
    this.onOpenVault,
  });

  @override
  State<ShieldInputPage> createState() => _ShieldInputPageState();
}

class _ShieldInputPageState extends State<ShieldInputPage> {
  final TextEditingController _textController = TextEditingController(
    text: SyntheticPreset.presets.first.text,
  );
  bool _flashEnabled = false;
  bool _gridEnabled = true;
  int _lastStep = 1;

  @override
  void initState() {
    super.initState();
    _syncRequestedMode();
    widget.requestedModeIndex?.addListener(_syncRequestedMode);
  }

  void _syncRequestedMode() {
    final idx = widget.requestedModeIndex?.value;
    if (idx == null || idx < 0 || idx >= ShieldInputMode.values.length) return;
    if (!mounted) return;
    final bloc = context.read<ShieldFlowBloc>();
    bloc.add(ShieldInputModeChanged(ShieldInputMode.values[idx]));
    if (bloc.state.step != 1 && !bloc.state.isRunning) {
      bloc.add(const ShieldStepChanged(1));
    }
  }

  @override
  void dispose() {
    widget.requestedModeIndex?.removeListener(_syncRequestedMode);
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(BuildContext context) async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['txt', 'csv', 'pdf', 'docx', 'jpg', 'jpeg', 'png'],
    );
    if (picked == null || picked.files.isEmpty || !context.mounted) return;
    final file = picked.files.single;
    context.read<ShieldFlowBloc>().add(
          ShieldFileSelected(
            fileName: file.name,
            filePath: file.path,
            fileSizeBytes: file.size,
          ),
        );
  }

  String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 0.1) return '${mb.toStringAsFixed(1)} MB';
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  String _rulePreview(BuildContext context, ProtectionMode mode) {
    final prefix = context.tr('shield.rulePreviewPrefix');
    final body = switch (mode) {
      ProtectionMode.personal => context.tr('shield.rulePersonal'),
      ProtectionMode.financial => context.tr('shield.ruleFinancial'),
      ProtectionMode.strict => context.tr('shield.ruleStrict'),
    };
    return '$prefix $body';
  }

  bool get _isOfflineMode =>
      sl.isRegistered<RuntimeConfig>() &&
      sl<RuntimeConfig>().apiMode == ApiMode.offline;

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return BlocConsumer<ShieldFlowBloc, ShieldFlowState>(
      listenWhen: (prev, curr) =>
          (prev.result != curr.result && curr.result != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.result != null) {
          context.read<ProtectionBloc>().add(
                ProtectionResultRecorded(
                  result: state.result!,
                  originalText: state.inputMode == ShieldInputMode.text
                      ? state.text
                      : SyntheticPreset.presets.first.text,
                ),
              );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: c.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final forward = state.step >= _lastStep;
        _lastStep = state.step;

        return Scaffold(
          appBar: widget.showAppBar
              ? AppBar(title: const Text('PRIVAGATE'))
              : null,
          body: SafeArea(
            top: widget.showAppBar,
            bottom: widget.showAppBar,
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                ShieldStepHeader(
                  currentStep: state.step,
                  canNavigate: !state.isRunning && !state.isPreparingExport,
                  onStepTapped: (step) => context
                      .read<ShieldFlowBloc>()
                      .add(ShieldStepChanged(step)),
                ),
                const SizedBox(height: 16),

                AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.stepSlide),
                  switchInCurve: AppMotion.easeOutCubic,
                  switchOutCurve: AppMotion.easeOut,
                  transitionBuilder: (child, animation) {
                    final dirSign = (forward ? 1.0 : -1.0) * (isRtl ? -1.0 : 1.0);
                    final offsetAnim = Tween<Offset>(
                      begin: Offset(dirSign * 0.08, 0),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: offsetAnim, child: child),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey('shield_step_${state.step}'),
                    child: switch (state.step) {
                      1 => _buildStep1SourceInput(context, state),
                      2 => _buildStep2ProtectionLevel(context, state),
                      3 => ShieldEnginePipelineView(
                          activeStage: state.engineStage,
                          processingProgress: state.processingProgress,
                          selectedSensitiveCount: state.selectedSensitiveCount,
                          replacedSensitiveCount: state.replacedSensitiveCount,
                          totalMatchedCount: state.result?.spans.length ?? 0,
                          mode: state.protectionLevel,
                        ),
                      4 when state.result != null => ShieldReviewGateView(
                          result: state.result!,
                          originalText: state.inputMode == ShieldInputMode.text
                              ? state.text
                              : SyntheticPreset.presets.first.text,
                          rescanPassed: state.rescanPassed,
                          leaksRemaining: state.leaksRemaining,
                          rescanChecking: state.rescanChecking,
                          initialPngBytes: state.initialPngBytes,
                          thresholdPngBytes: state.thresholdPngBytes,
                          testDestination: state.testDestination,
                          destinationTestStatus: state.destinationTestStatus,
                          onDestinationChanged: (dest) => context
                              .read<ShieldFlowBloc>()
                              .add(ShieldDestinationChanged(dest)),
                          onTestOriginal: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldTestOriginalRequested()),
                          onTestProtected: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldTestProtectedRequested()),
                          onBackToLevel: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldStepChanged(2)),
                          onRerunRescan: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldRescanRequested()),
                          onConfirmCertificate: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldProceedToEditor()),
                        ),
                      5 when state.result != null => ShieldEditPrepView(
                          editedText: state.editedProtectedText,
                          mode: state.protectionLevel,
                          countsByType: state.result!.countsByType,
                          selectedFormat: state.selectedFormat,
                          customFilename: state.customFilename,
                          includeComplianceHeader:
                              state.includeComplianceHeader,
                          includeEntitySummary: state.includeEntitySummary,
                          promptPreset: state.promptPreset,
                          editRescanPassed: state.editRescanPassed,
                          editLeaksDetected: state.editLeaksDetected,
                          isPreparingExport: state.isPreparingExport,
                          onTextEdited: (txt) => context
                              .read<ShieldFlowBloc>()
                              .add(ShieldProtectedTextEdited(txt)),
                          onMaskSelection: (start, end) => context
                              .read<ShieldFlowBloc>()
                              .add(
                                ShieldCustomSpanMasked(
                                  start: start,
                                  end: end,
                                ),
                              ),
                          onConfigChanged: ({
                            format,
                            filename,
                            includeComplianceHeader,
                            includeEntitySummary,
                            promptPreset,
                          }) =>
                              context.read<ShieldFlowBloc>().add(
                                    ShieldExportConfigUpdated(
                                      format: format,
                                      filename: filename,
                                      includeComplianceHeader:
                                          includeComplianceHeader,
                                      includeEntitySummary:
                                          includeEntitySummary,
                                      promptPreset: promptPreset,
                                    ),
                                  ),
                          onBackToReview: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldStepChanged(4)),
                          onCertifyAndPrepare: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldProceedToCertificate()),
                        ),
                      6 when state.result != null && state.certificate != null =>
                        ShieldCertificateView(
                          result: state.result!,
                          certificate: state.certificate!,
                          preparedExport: state.preparedExport,
                          reverifyStatus: state.certReverifyStatus,
                          onReverifyCertificate: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldCertificateReverifyRequested()),
                          onBackToEditor: () => context
                              .read<ShieldFlowBloc>()
                              .add(const ShieldStepChanged(5)),
                          onOpenVault: () => widget.onOpenVault?.call(),
                          onProtectAnother: () {
                            _textController.text =
                                SyntheticPreset.presets.first.text;
                            context
                                .read<ShieldFlowBloc>()
                                .add(const ShieldFlowReset());
                          },
                        ),
                      _ => _buildStep1SourceInput(context, state),
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep1SourceInput(BuildContext context, ShieldFlowState state) {
    final c = context.privagateColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isOfflineMode) ...[
          PrivagateTrustBanner(
            tone: PrivagateBannerTone.info,
            icon: Icons.wifi_off_rounded,
            title: context.tr('shield.modeOfflineBannerTitle'),
            subtitle: context.tr('shield.modeOfflineBannerBody'),
          ),
          const SizedBox(height: 12),
        ],

        // Top 3-Segment Input Switcher: Text | File | Scan
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.tokenBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.hairlineBorder),
          ),
          child: Row(
            children: [
              _TopModePill(
                label: context.tr('shield.tabText'),
                selected: state.inputMode == ShieldInputMode.text,
                onTap: () => context
                    .read<ShieldFlowBloc>()
                    .add(const ShieldInputModeChanged(ShieldInputMode.text)),
              ),
              _TopModePill(
                label: context.tr('shield.tabFile'),
                selected: state.inputMode == ShieldInputMode.file,
                onTap: () => context
                    .read<ShieldFlowBloc>()
                    .add(const ShieldInputModeChanged(ShieldInputMode.file)),
              ),
              _TopModePill(
                label: context.tr('shield.tabScan'),
                selected: state.inputMode == ShieldInputMode.scan,
                onTap: () => context
                    .read<ShieldFlowBloc>()
                    .add(const ShieldInputModeChanged(ShieldInputMode.scan)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.fast),
          child: switch (state.inputMode) {
            ShieldInputMode.text => _buildTextInputPanel(context, state),
            ShieldInputMode.file => _buildFileInputPanel(context, state),
            ShieldInputMode.scan => _buildScanInputPanel(context),
          },
        ),

        if (state.inputMode != ShieldInputMode.scan) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          PrivagatePrimaryCta(
            label: context.tr('shield.continueToLevel'),
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              FocusScope.of(context).unfocus();
              context.read<ShieldFlowBloc>().add(const ShieldStepChanged(2));
            },
          ),
        ],
      ],
    );
  }

  Widget _buildTextInputPanel(BuildContext context, ShieldFlowState state) {
    final c = context.privagateColors;
    final textDir = TextDirectionHelper.resolve(_textController.text);

    return Column(
      key: const ValueKey('panel_text'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SyntheticPreset.presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final preset = SyntheticPreset.presets[index];
              return ChoiceChip(
                label: Text(preset.title),
                selected: preset.id == state.activePresetId,
                onSelected: (_) {
                  _textController.text = preset.text;
                  context.read<ShieldFlowBloc>().add(
                        ShieldTextUpdated(
                          text: preset.text,
                          presetId: preset.id,
                          docCategory: preset.docCategory,
                          recommendedMode: preset.recommendedMode,
                        ),
                      );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // WhatsApp-style unified Text Composer Card
        PrivagateSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                child: Directionality(
                  textDirection: textDir,
                  child: TextField(
                    controller: _textController,
                    maxLines: 7,
                    minLines: 5,
                    onChanged: (value) {
                      context.read<ShieldFlowBloc>().add(
                            ShieldTextUpdated(text: value, presetId: ''),
                          );
                    },
                    textAlign: textDir == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    style: AppTypography.bodyDocument,
                    decoration: InputDecoration(
                      hintText: context.tr('shield.inputHint'),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: c.tokenBackground,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppSpacing.cardRadius - 1),
                  ),
                  border: Border(top: BorderSide(color: c.hairlineBorder)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.text_fields_rounded,
                      size: 14,
                      color: c.mutedInk,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_textController.text.length} chars • ${textDir == TextDirection.rtl ? 'RTL' : 'LTR'}',
                      style: AppTypography.monoCode.copyWith(
                        fontSize: 11,
                        color: c.mutedInk,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        _textController.clear();
                        context.read<ShieldFlowBloc>().add(
                              const ShieldTextUpdated(text: '', presetId: ''),
                            );
                      },
                      icon: const Icon(Icons.clear_rounded, size: 15),
                      label: Text(
                        context.tr('shield.clear'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFileInputPanel(BuildContext context, ShieldFlowState state) {
    final c = context.privagateColors;
    final isImageSelected =
        OnDeviceImageProcessor.isImageFilename(state.selectedFileName) &&
            state.selectedFilePath != null;

    return Column(
      key: const ValueKey('panel_file'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isOfflineMode) ...[
          PrivagateSurfaceCard(
            backgroundColor: isImageSelected ? c.accentSoft : c.tokenBackground,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  isImageSelected
                      ? Icons.image_outlined
                      : Icons.info_outline_rounded,
                  size: 17,
                  color: isImageSelected ? c.primaryAction : c.primaryInk,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isImageSelected
                        ? 'Image ready for local PNG normalization, luminance & inverted threshold preprocessing.'
                        : context.tr('shield.offlineFileUnsupported'),
                    style: AppTypography.caption.copyWith(color: c.primaryInk),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        // Unified Attachment Composer Card
        PrivagateSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.cardRadius - 1),
                ),
                onTap: () => _pickFile(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.hairlineBorder),
                        ),
                        child: Icon(
                          Icons.attach_file_rounded,
                          size: 28,
                          color: c.primaryAction,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('shield.selectDocument'),
                        textAlign: TextAlign.center,
                        style: AppTypography.cardTitle.copyWith(
                          color: c.primaryInk,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        context.tr('shield.maxSizeLocal'),
                        style: AppTypography.caption.copyWith(color: c.mutedInk),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.easeOutCubic,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surfaceSoft,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppSpacing.cardRadius - 1),
                    ),
                    border: Border(top: BorderSide(color: c.hairlineBorder)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.hairlineBorder),
                        ),
                        child: Icon(
                          isImageSelected
                              ? Icons.image_outlined
                              : Icons.picture_as_pdf_outlined,
                          color: c.primaryAction,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.selectedFileName,
                              style: AppTypography.cardTitle.copyWith(
                                fontSize: 13.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatBytes(state.selectedFileSizeBytes),
                              style: AppTypography.tabularMeta,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.verifiedSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: c.verified.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.done_all_rounded,
                              size: 12,
                              color: c.verified,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.tr('shield.readyToScan'),
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: c.primaryInk,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isImageSelected) ...[
          const SizedBox(height: 12),
          PrivagateSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PrivagateSectionHeader(
                  title: 'OCR IMAGE ADJUSTMENTS',
                  trailing: Text(
                    '${state.imageAdjustments.rotation}°',
                    style: AppTypography.monoCode.copyWith(color: c.mutedInk),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.read<ShieldFlowBloc>().add(
                              ShieldImageAdjustmentsUpdated(
                                rotation:
                                    (state.imageAdjustments.rotation - 90 + 360) %
                                        360,
                              ),
                            ),
                        icon: const Icon(Icons.rotate_left_rounded, size: 16),
                        label: const Text('Rotate left'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.read<ShieldFlowBloc>().add(
                              ShieldImageAdjustmentsUpdated(
                                rotation:
                                    (state.imageAdjustments.rotation + 90) % 360,
                              ),
                            ),
                        icon: const Icon(Icons.rotate_right_rounded, size: 16),
                        label: const Text('Rotate right'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: 78,
                      child: Text(
                        'Contrast',
                        style: TextStyle(color: c.mutedInk, fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: state.imageAdjustments.contrast.toDouble(),
                        min: 70,
                        max: 180,
                        activeColor: c.primaryAction,
                        onChanged: (v) => context.read<ShieldFlowBloc>().add(
                              ShieldImageAdjustmentsUpdated(
                                contrast: v.round(),
                              ),
                            ),
                      ),
                    ),
                    Text(
                      '${state.imageAdjustments.contrast}%',
                      style: AppTypography.monoCode.copyWith(color: c.primaryInk),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 78,
                      child: Text(
                        'Brightness',
                        style: TextStyle(color: c.mutedInk, fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: state.imageAdjustments.brightness.toDouble(),
                        min: -30,
                        max: 30,
                        activeColor: c.primaryAction,
                        onChanged: (v) => context.read<ShieldFlowBloc>().add(
                              ShieldImageAdjustmentsUpdated(
                                brightness: v.round(),
                              ),
                            ),
                      ),
                    ),
                    Text(
                      '${state.imageAdjustments.brightness}',
                      style: AppTypography.monoCode.copyWith(color: c.primaryInk),
                    ),
                  ],
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeTrackColor: c.primaryAction,
                  value: state.imageAdjustments.grayscale,
                  onChanged: (v) => context.read<ShieldFlowBloc>().add(
                        ShieldImageAdjustmentsUpdated(grayscale: v),
                      ),
                  title: Text(
                    'Black & white',
                    style: TextStyle(
                      color: c.primaryInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScanInputPanel(BuildContext context) {
    final c = context.privagateColors;

    return Container(
      key: const ValueKey('panel_scan'),
      decoration: BoxDecoration(
        color: AppColors.sovereignNavy,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 9, color: c.verified),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.tr('shield.alignDocument'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.primaryInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ShieldScanLaserFrame(gridEnabled: _gridEnabled),
          const SizedBox(height: 12),
          Text(
            context.tr('shield.opencvCaption'),
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ScanCircleAction(
                icon: _flashEnabled
                    ? Icons.flash_on_rounded
                    : Icons.flash_off_rounded,
                active: _flashEnabled,
                onTap: () => setState(() => _flashEnabled = !_flashEnabled),
              ),
              const SizedBox(width: 14),
              _ScanCircleAction(
                icon: Icons.grid_view_rounded,
                active: _gridEnabled,
                onTap: () => setState(() => _gridEnabled = !_gridEnabled),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: () {
                  unawaited(HapticFeedback.lightImpact());
                  context
                      .read<ShieldFlowBloc>()
                      .add(const ShieldStepChanged(2));
                },
                child: Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              context.tr('shield.holdSteady'),
              style: TextStyle(
                color: c.primaryInk,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2ProtectionLevel(
    BuildContext context,
    ShieldFlowState state,
  ) {
    final c = context.privagateColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrivagateSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrivagateSectionHeader(
                title: context.tr('shield.protectionLevel'),
              ),
              const SizedBox(height: 10),
              ModeSegmentedToggle(
                selectedMode: state.protectionLevel,
                onChanged: (mode) => context
                    .read<ShieldFlowBloc>()
                    .add(ShieldLevelSelected(mode)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: c.tokenBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.hairlineBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.rule_rounded,
                      size: 16,
                      color: c.primaryInk,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _rulePreview(context, state.protectionLevel),
                        style: TextStyle(
                          color: c.primaryInk,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () => context
                  .read<ShieldFlowBloc>()
                  .add(const ShieldStepChanged(1)),
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: Text(context.tr('shield.back')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrivagatePrimaryCta(
                label: state.inputMode == ShieldInputMode.text
                    ? context.tr('shield.protectText')
                    : context.tr('shield.protectDocument'),
                icon: Icons.shield_outlined,
                onPressed: () => context
                    .read<ShieldFlowBloc>()
                    .add(const ShieldPipelineStarted()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TopModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: AppMotion.duration(context, AppMotion.fast),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: c.primaryInk.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? c.primaryInk : c.mutedInk,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanCircleAction extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ScanCircleAction({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? c.verified.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }
}
