import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/engine/local_export_formatter.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';

enum _Step5Mode { edit, preview }

/// Step 5 — WhatsApp-Style Single Inline Composer, Personalization & Export Prep.
///
/// Uses [ProtectedTextEditingController] so `[PERSON_1]` / `[RIB_1]` tokens
/// highlight inline inside one unified editable card (no duplicate preview box),
/// attaches a WhatsApp-style bottom composer bar (`✓✓ 0 Leaks` / `Mask
/// Selection`), triggers a horizontal micro-shake (`±6px`) on leaked edits, and
/// collapses export personalization neatly inside an expandable card.
class ShieldEditPrepView extends StatefulWidget {
  final String editedText;
  final ProtectionMode mode;
  final Map<String, int> countsByType;
  final ExportFormat selectedFormat;
  final String customFilename;
  final bool includeComplianceHeader;
  final bool includeEntitySummary;
  final AiPromptPreset promptPreset;
  final bool editRescanPassed;
  final int editLeaksDetected;
  final bool isPreparingExport;
  final ValueChanged<String> onTextEdited;
  final void Function(int start, int end) onMaskSelection;
  final void Function({
    ExportFormat? format,
    String? filename,
    bool? includeComplianceHeader,
    bool? includeEntitySummary,
    AiPromptPreset? promptPreset,
  }) onConfigChanged;
  final VoidCallback onBackToReview;
  final VoidCallback onCertifyAndPrepare;

  const ShieldEditPrepView({
    super.key,
    required this.editedText,
    required this.mode,
    required this.countsByType,
    required this.selectedFormat,
    required this.customFilename,
    required this.includeComplianceHeader,
    required this.includeEntitySummary,
    required this.promptPreset,
    required this.editRescanPassed,
    required this.editLeaksDetected,
    required this.isPreparingExport,
    required this.onTextEdited,
    required this.onMaskSelection,
    required this.onConfigChanged,
    required this.onBackToReview,
    required this.onCertifyAndPrepare,
  });

  @override
  State<ShieldEditPrepView> createState() => _ShieldEditPrepViewState();
}

class _ShieldEditPrepViewState extends State<ShieldEditPrepView>
    with SingleTickerProviderStateMixin {
  late final ProtectedTextEditingController _editorController;
  late final TextEditingController _filenameController;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeOffset;

  _Step5Mode _viewMode = _Step5Mode.edit;
  bool _optionsExpanded = false;

  @override
  void initState() {
    super.initState();
    _editorController = ProtectedTextEditingController(text: widget.editedText);
    _filenameController = TextEditingController(text: widget.customFilename);
    _shakeController = AnimationController(
      vsync: this,
      duration: AppMotion.errorShake,
    );
    _shakeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: AppMotion.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shakeController.duration = AppMotion.duration(
      context,
      AppMotion.errorShake,
    );
  }

  @override
  void didUpdateWidget(covariant ShieldEditPrepView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editedText != _editorController.text) {
      _editorController.value = TextEditingValue(
        text: widget.editedText,
        selection: TextSelection.collapsed(offset: widget.editedText.length),
      );
    }
    if (widget.customFilename != _filenameController.text) {
      _filenameController.text = widget.customFilename;
    }
    if (oldWidget.editLeaksDetected == 0 && widget.editLeaksDetected > 0) {
      unawaited(HapticFeedback.lightImpact());
      if ((_shakeController.duration ?? Duration.zero) > Duration.zero) {
        _shakeController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _editorController.dispose();
    _filenameController.dispose();
    super.dispose();
  }

  bool get _hasSelection {
    final sel = _editorController.selection;
    return sel.isValid && !sel.isCollapsed && sel.end > sel.start;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final textDir = TextDirectionHelper.resolve(_editorController.text);
    final previewString = LocalExportFormatter.composePlainDocument(
      LocalExportRequest(
        protectedText: widget.editedText,
        format: widget.selectedFormat,
        filename: widget.customFilename,
        mode: widget.mode,
        countsByType: widget.countsByType,
        includeComplianceHeader: widget.includeComplianceHeader,
        includeEntitySummary: widget.includeEntitySummary,
        promptPreset: widget.promptPreset,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Edit | Final Preview Toggle
        SegmentedButton<_Step5Mode>(
          segments: [
            ButtonSegment<_Step5Mode>(
              value: _Step5Mode.edit,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.tr('shield.step5EditTab'),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
              icon: const Icon(Icons.edit_note_rounded, size: 17),
            ),
            ButtonSegment<_Step5Mode>(
              value: _Step5Mode.preview,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.tr('shield.step5PreviewTab'),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
              icon: const Icon(Icons.preview_rounded, size: 17),
            ),
          ],
          selected: {_viewMode},
          onSelectionChanged: (sel) => setState(() => _viewMode = sel.first),
        ),
        const SizedBox(height: 12),

        // Unified Single-Box WhatsApp Composer / Preview Bubble
        PrivagateSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSize(
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.fast),
                  child: _viewMode == _Step5Mode.edit
                      ? Padding(
                          key: const ValueKey('whatsapp_edit'),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                          child: Directionality(
                            textDirection: textDir,
                            child: TextField(
                              controller: _editorController,
                              maxLines: 8,
                              minLines: 5,
                              onChanged: widget.onTextEdited,
                              textAlign: textDir == TextDirection.rtl
                                  ? TextAlign.right
                                  : TextAlign.left,
                              style: AppTypography.bodyDocument,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          key: const ValueKey('whatsapp_preview'),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${widget.customFilename}.${widget.selectedFormat.extension}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.monoCode,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.tokenBackground,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: c.hairlineBorder,
                                      ),
                                    ),
                                    child: Text(
                                      widget.selectedFormat.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: AppTypography.monoCode.copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              HighlightedProtectedText(text: previewString),
                            ],
                          ),
                        ),
                ),
              ),

              // Attached WhatsApp-style bottom composer bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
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
                    // Shaking leak indicator / verified receipt pill
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _shakeOffset,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(_shakeOffset.value, 0),
                          child: child,
                        ),
                        child: AnimatedContainer(
                          duration: AppMotion.duration(context, AppMotion.fast),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: widget.editRescanPassed
                                ? c.verifiedSoft
                                : c.dangerSoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: widget.editRescanPassed
                                  ? c.verified.withValues(alpha: 0.35)
                                  : c.danger.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.editRescanPassed
                                    ? Icons.done_all_rounded
                                    : Icons.gpp_maybe_rounded,
                                size: 15,
                                color: widget.editRescanPassed
                                    ? c.verified
                                    : c.danger,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  widget.editRescanPassed
                                      ? '0 Leaks'
                                      : '${widget.editLeaksDetected} Leak(s) — mask before export',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: widget.editRescanPassed
                                        ? c.verified
                                        : c.danger,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_viewMode == _Step5Mode.edit)
                      ListenableBuilder(
                        listenable: _editorController,
                        builder: (context, _) {
                          final active = _hasSelection;
                          return AnimatedOpacity(
                            duration: AppMotion.duration(
                              context,
                              AppMotion.fast,
                            ),
                            opacity: active ? 1.0 : 0.48,
                            child: AnimatedScale(
                              duration: AppMotion.duration(
                                context,
                                AppMotion.fast,
                              ),
                              scale: active ? 1.0 : 0.96,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor:
                                      active ? c.primaryInk : Colors.white,
                                  foregroundColor:
                                      active ? Colors.white : c.mutedInk,
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  side: active
                                      ? null
                                      : BorderSide(color: c.hairlineBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onPressed: active
                                    ? () {
                                        final sel =
                                            _editorController.selection;
                                        widget.onMaskSelection(
                                          sel.start,
                                          sel.end,
                                        );
                                      }
                                    : null,
                                icon: const Icon(
                                  Icons.visibility_off_outlined,
                                  size: 14,
                                ),
                                label: Text(
                                  context.tr('shield.step5MaskSelection'),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Collapsible Export & Personalization Card
        PrivagateSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                onTap: () =>
                    setState(() => _optionsExpanded = !_optionsExpanded),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: c.primaryInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.customFilename}.${widget.selectedFormat.extension}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardTitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.selectedFormat.label} • '
                              '${widget.includeComplianceHeader ? 'Stamp ON' : 'No Stamp'} • '
                              '${widget.promptPreset.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        duration: AppMotion.duration(context, AppMotion.fast),
                        turns: _optionsExpanded ? 0.5 : 0.0,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: c.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.easeOutCubic,
                child: _optionsExpanded
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Divider(height: 14),
                            TextField(
                              controller: _filenameController,
                              onChanged: (v) =>
                                  widget.onConfigChanged(filename: v),
                              style: AppTypography.monoCode.copyWith(
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: context.tr('shield.step5Filename'),
                                prefixIcon: const Icon(
                                  Icons.drive_file_rename_outline_rounded,
                                  size: 18,
                                ),
                                suffixText:
                                    '.${widget.selectedFormat.extension}',
                              ),
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: widget.includeComplianceHeader,
                              onChanged: (v) => widget.onConfigChanged(
                                includeComplianceHeader: v,
                              ),
                              title: Text(
                                context.tr('shield.step5Watermark'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: widget.includeEntitySummary,
                              onChanged: (v) => widget.onConfigChanged(
                                includeEntitySummary: v,
                              ),
                              title: Text(
                                context.tr('shield.step5SummaryTable'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Divider(height: 14),
                            Text(
                              context.tr('shield.step5AiPreset'),
                              style: AppTypography.sectionOverline,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: AiPromptPreset.values.map((preset) {
                                final selected = preset == widget.promptPreset;
                                return ChoiceChip(
                                  label: Text(preset.label),
                                  selected: selected,
                                  onSelected: (_) => widget.onConfigChanged(
                                    promptPreset: preset,
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.tr('shield.step5ExportFormat'),
                              style: AppTypography.sectionOverline,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: ExportFormat.values.map((fmt) {
                                final selected = fmt == widget.selectedFormat;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () =>
                                      widget.onConfigChanged(format: fmt),
                                  child: AnimatedContainer(
                                    duration: AppMotion.duration(
                                      context,
                                      AppMotion.fast,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? c.primaryInk
                                          : c.tokenBackground,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selected
                                            ? c.primaryInk
                                            : c.hairlineBorder,
                                      ),
                                    ),
                                    child: Text(
                                      fmt.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : c.tokenForeground,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            OutlinedButton.icon(
              onPressed:
                  widget.isPreparingExport ? null : widget.onBackToReview,
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: Text(context.tr('shield.back')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrivagatePrimaryCta(
                label: context.tr('shield.step5CertifyCta'),
                icon: Icons.workspace_premium_outlined,
                isLoading: widget.isPreparingExport,
                onPressed: widget.editRescanPassed
                    ? widget.onCertifyAndPrepare
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
