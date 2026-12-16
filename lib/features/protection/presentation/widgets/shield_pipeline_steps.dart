import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privagate_mobile/core/engine/local_export_formatter.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/security/screen_protection_service.dart';
import 'package:privagate_mobile/core/security/temp_file_scrubber.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/protection/domain/entities/detected_span.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/shield_flow_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/entity_badge_chip.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Step 3 — Live 5-stage web-aligned Shield Engine pipeline with progress bar.
class ShieldEnginePipelineView extends StatelessWidget {
  final int activeStage; // 1..5
  final int processingProgress; // 0..100
  final int selectedSensitiveCount;
  final int replacedSensitiveCount;
  final int totalMatchedCount;
  final ProtectionMode mode;

  const ShieldEnginePipelineView({
    super.key,
    required this.activeStage,
    this.processingProgress = 0,
    this.selectedSensitiveCount = 0,
    this.replacedSensitiveCount = 0,
    this.totalMatchedCount = 0,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final stages = [
      (
        1,
        'PNG normalization',
        'Normalizing document source locally',
        Icons.image_outlined,
      ),
      (
        2,
        'Pixel luminance analysis',
        'Converting brightness & contrast pass',
        Icons.tonality_rounded,
      ),
      (
        3,
        'Inverted threshold mapping',
        'Light pixels -> #000000; dark -> #FFFFFF',
        Icons.contrast_rounded,
      ),
      (
        4,
        'Select sensitive data',
        totalMatchedCount > 0
            ? 'Highlighting detected spans ($selectedSensitiveCount / $totalMatchedCount)'
            : 'Scanning text for sensitive entities',
        Icons.radar_rounded,
      ),
      (
        5,
        'Replace values slowly',
        totalMatchedCount > 0
            ? 'Replacing with [TYPE_001] tokens ($replacedSensitiveCount / $totalMatchedCount)'
            : 'Finalizing canonical pseudonymization',
        Icons.verified_user_outlined,
      ),
    ];

    return PrivagateSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.hairlineBorder),
                ),
                child: Icon(Icons.shield_rounded, color: c.primaryAction, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCAL PROCESSING',
                      style: AppTypography.sectionOverline.copyWith(
                        color: c.primaryAction,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('shield.step3Title'),
                      style: AppTypography.cardTitle.copyWith(color: c.primaryInk),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${mode.label} • Zero-PII Static Engine',
                      style: AppTypography.caption.copyWith(color: c.mutedInk),
                    ),
                  ],
                ),
              ),
              Text(
                '${processingProgress.clamp(0, 100)}%',
                style: AppTypography.heroKpi.copyWith(
                  fontSize: 20,
                  color: c.primaryAction,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: processingProgress.clamp(0, 100) / 100.0,
              minHeight: 7,
              backgroundColor: c.tokenBackground,
              valueColor: AlwaysStoppedAnimation<Color>(c.accent),
            ),
          ),
          const SizedBox(height: 16),
          for (final stage in stages) ...[
            _EngineStageTile(
              stageNumber: stage.$1,
              label: stage.$2,
              detail: stage.$3,
              icon: stage.$4,
              currentStage: activeStage,
            ),
            if (stage.$1 < 5) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

class _EngineStageTile extends StatelessWidget {
  final int stageNumber;
  final String label;
  final String detail;
  final IconData icon;
  final int currentStage;

  const _EngineStageTile({
    required this.stageNumber,
    required this.label,
    required this.detail,
    required this.icon,
    required this.currentStage,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final done = currentStage > stageNumber;
    final running = currentStage == stageNumber;
    final dur = AppMotion.duration(context, AppMotion.engineStagger);

    return AnimatedContainer(
      duration: dur,
      curve: AppMotion.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: done
            ? c.verifiedSoft
            : (running ? c.accentSoft : c.card),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: done
              ? c.verified.withValues(alpha: 0.45)
              : (running ? c.primaryAction : c.hairlineBorder),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: done ? c.verified : (running ? c.primaryAction : c.mutedInk),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$stageNumber. $label',
                  style: TextStyle(
                    color: done || running ? c.primaryInk : c.mutedInk,
                    fontSize: 13,
                    fontWeight: done || running ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.mutedInk,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedScale(
            duration: dur,
            scale: done ? 1.0 : 0.85,
            child: done
                ? Icon(Icons.check_circle_rounded, size: 19, color: c.verified)
                : (running
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.primaryAction,
                        ),
                      )
                    : Icon(
                        Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: c.hairlineBorder,
                      )),
          ),
        ],
      ),
    );
  }
}

enum _ReviewTab { raw, protected, entities }

/// Step 4 — Review & Mandatory Re-scan Gate (`Raw | Protected | Entities`).
///
/// Automatically activates native `FLAG_SECURE` + app-switcher privacy overlay
/// when viewing the `Raw` tab, and blocks proceeding to Step 5 unless
/// `rescanPassed` (`0 Leaks Remaining`) is satisfied.
class ShieldReviewGateView extends StatefulWidget {
  final ProtectionResult result;
  final String? originalText;
  final bool rescanPassed;
  final int leaksRemaining;
  final bool rescanChecking;
  final Uint8List? initialPngBytes;
  final Uint8List? thresholdPngBytes;
  final String testDestination;
  final DestinationTestStatus destinationTestStatus;
  final ValueChanged<String>? onDestinationChanged;
  final VoidCallback? onTestOriginal;
  final VoidCallback? onTestProtected;
  final VoidCallback onBackToLevel;
  final VoidCallback onRerunRescan;
  final VoidCallback onConfirmCertificate;

  const ShieldReviewGateView({
    super.key,
    required this.result,
    required this.originalText,
    required this.rescanPassed,
    required this.leaksRemaining,
    required this.rescanChecking,
    this.initialPngBytes,
    this.thresholdPngBytes,
    this.testDestination = 'ChatGPT Test',
    this.destinationTestStatus = DestinationTestStatus.idle,
    this.onDestinationChanged,
    this.onTestOriginal,
    this.onTestProtected,
    required this.onBackToLevel,
    required this.onRerunRescan,
    required this.onConfirmCertificate,
  });

  @override
  State<ShieldReviewGateView> createState() => _ShieldReviewGateViewState();
}

class _ShieldReviewGateViewState extends State<ShieldReviewGateView>
    with SensitiveScreenMixin {
  _ReviewTab _tab = _ReviewTab.protected;

  @override
  bool get isSensitiveActive => _tab == _ReviewTab.raw;

  void _setTab(_ReviewTab next) {
    setState(() => _tab = next);
    updateSensitiveState(next == _ReviewTab.raw);
  }

  Future<void> _copyWithGuard(BuildContext context) async {
    final c = context.privagateColors;
    if (_tab == _ReviewTab.raw &&
        (widget.originalText?.trim().isNotEmpty ?? false)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Copy Raw PII?'),
          content: const Text(
            'You are about to copy unmasked PII to the device clipboard. '
            'Only proceed if required for authorized audit review.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(ctx.tr('vault.cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: c.danger),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Copy Raw'),
            ),
          ],
        ),
      );
      if (confirm != true || !context.mounted) return;
      await Clipboard.setData(ClipboardData(text: widget.originalText!));
      return;
    }

    unawaited(HapticFeedback.lightImpact());
    await Clipboard.setData(ClipboardData(text: widget.result.protectedText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('result.copiedSnackbar')),
          backgroundColor: c.verified,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final r = widget.result;
    final verifiedTypes = <String>{
      for (final s in r.spans)
        if (s.checksumValid == true) s.type,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Compact telemetry + utility retention header
        PrivagateSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    SourceStatusBadge(source: r.source, compact: true),
                    _MiniMetricChip(
                      icon: Icons.bolt_rounded,
                      label: '${r.latencyMs.toStringAsFixed(1)} ms',
                    ),
                    _MiniMetricChip(
                      icon: Icons.auto_graph_rounded,
                      label: '${r.utilityRetentionPct.toStringAsFixed(0)}% Utility',
                    ),
                    _MiniMetricChip(
                      icon: Icons.shield_outlined,
                      label: '${r.totalEntitiesMasked} masked',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Mandatory Re-scan Gate Banner
        PrivagateSurfaceCard(
          backgroundColor: widget.rescanPassed ? c.verifiedSoft : c.dangerSoft,
          borderColor: widget.rescanPassed
              ? c.verified.withValues(alpha: 0.4)
              : c.danger.withValues(alpha: 0.45),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                widget.rescanPassed
                    ? Icons.verified_user_rounded
                    : Icons.gpp_maybe_rounded,
                color: widget.rescanPassed ? c.verified : c.danger,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.rescanPassed
                      ? context.tr('shield.rescanPassed')
                      : '${context.tr('shield.rescanFailed')} (${widget.leaksRemaining})',
                  style: TextStyle(
                    color: widget.rescanPassed ? c.verified : c.danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.rescanChecking ? null : widget.onRerunRescan,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: c.primaryInk,
                ),
                child: Text(
                  widget.rescanChecking
                      ? '...'
                      : context.tr('shield.recheckLeaks'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (r.overMaskingWarnings.isNotEmpty) ...[
          PrivagateSurfaceCard(
            backgroundColor: c.dangerSoft,
            borderColor: c.danger.withValues(alpha: 0.35),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: c.danger,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Over-Masking Warning',
                      style: TextStyle(
                        color: c.danger,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final w in r.overMaskingWarnings)
                  Text(
                    '• $w',
                    style: TextStyle(color: c.primaryInk, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Single-line Segmented Control: Raw | Protected | Entities
        SegmentedButton<_ReviewTab>(
          segments: const [
            ButtonSegment<_ReviewTab>(
              value: _ReviewTab.raw,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Raw', maxLines: 1, softWrap: false),
              ),
              icon: Icon(Icons.visibility_outlined, size: 16),
            ),
            ButtonSegment<_ReviewTab>(
              value: _ReviewTab.protected,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Protected', maxLines: 1, softWrap: false),
              ),
              icon: Icon(Icons.shield_outlined, size: 16),
            ),
            ButtonSegment<_ReviewTab>(
              value: _ReviewTab.entities,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Entities', maxLines: 1, softWrap: false),
              ),
              icon: Icon(Icons.list_alt_rounded, size: 16),
            ),
          ],
          selected: {_tab},
          onSelectionChanged: (sel) => _setTab(sel.first),
        ),
        const SizedBox(height: 12),

        // Review Body
        AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.fast),
          child: switch (_tab) {
            _ReviewTab.raw => _RawReviewCard(
                key: const ValueKey('review_raw'),
                originalText: widget.originalText,
                spans: r.spans,
              ),
            _ReviewTab.protected => PrivagateSurfaceCard(
                key: const ValueKey('review_protected'),
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('result.safeTextTitle'),
                            style: AppTypography.cardTitle,
                          ),
                          IconButton(
                            tooltip: context.tr('result.copyForAi'),
                            onPressed: () => _copyWithGuard(context),
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: HighlightedProtectedText(text: r.protectedText),
                    ),
                    if (r.countsByType.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: r.countsByType.entries.map((entry) {
                            return EntityBadgeChip(
                              entityType: entry.key,
                              count: entry.value,
                              checksumVerified:
                                  verifiedTypes.contains(entry.key),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    // WhatsApp-style verified message receipt footer
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: c.tokenBackground,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(AppSpacing.cardRadius - 1),
                        ),
                        border: Border(
                          top: BorderSide(color: c.hairlineBorder),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${r.totalEntitiesMasked} masked',
                            style: AppTypography.monoCode.copyWith(
                              fontSize: 11,
                              color: c.mutedInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            widget.rescanPassed
                                ? Icons.done_all_rounded
                                : Icons.error_outline_rounded,
                            size: 15,
                            color: widget.rescanPassed ? c.verified : c.danger,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.leaksRemaining} Leaks',
                            style: AppTypography.monoCode.copyWith(
                              fontSize: 11,
                              color:
                                  widget.rescanPassed ? c.verified : c.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            _ReviewTab.entities => PrivagateSurfaceCard(
                key: const ValueKey('review_entities'),
                child: r.spans.isEmpty
                    ? const Text(
                        'No entities detected.',
                        style: AppTypography.caption,
                      )
                    : Column(
                        children: r.spans.map((span) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                IntrinsicWidth(
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 74,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.tokenBackground,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: c.hairlineBorder,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      span.type,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: AppTypography.monoCode.copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    span.placeholder,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.monoCode.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.tokenBackground,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: c.hairlineBorder),
                                  ),
                                  child: Text(
                                    '${span.start}–${span.end}',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: AppTypography.monoCode.copyWith(
                                      color: c.mutedInk,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
          },
        ),
        const SizedBox(height: 14),

        // Image Pixel Preprocessing Pair (when image file was processed)
        if (widget.initialPngBytes != null &&
            widget.thresholdPngBytes != null) ...[
          _ImagePrepComparisonCard(
            initialPng: widget.initialPngBytes!,
            thresholdPng: widget.thresholdPngBytes!,
          ),
          const SizedBox(height: 14),
        ],

        // C4 Evaluation Metrics (aligned with web ScannerModule)
        if (r.c4Metrics != null) ...[
          _C4MetricsCard(metrics: r.c4Metrics!),
          const SizedBox(height: 14),
        ],

        // Static Destination Enforcement Simulation (aligned with web ScannerModule)
        if (widget.onTestOriginal != null && widget.onTestProtected != null) ...[
          _DestinationEnforcementCard(
            selectedDestination: widget.testDestination,
            status: widget.destinationTestStatus,
            onDestinationChanged: widget.onDestinationChanged,
            onTestOriginal: widget.onTestOriginal!,
            onTestProtected: widget.onTestProtected!,
          ),
          const SizedBox(height: 14),
        ],

        // Reversible Step Controls
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: widget.onBackToLevel,
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: Text(context.tr('shield.back')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrivagatePrimaryCta(
                label: context.tr('shield.proceedToEditor'),
                icon: Icons.edit_note_rounded,
                onPressed:
                    widget.rescanPassed ? widget.onConfirmCertificate : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RawReviewCard extends StatelessWidget {
  final String? originalText;
  final List<DetectedSpan> spans;

  const _RawReviewCard({
    super.key,
    required this.originalText,
    required this.spans,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final text = originalText;
    if (text == null || text.isEmpty) {
      return const PrivagateSurfaceCard(
        child: Text(
          'Raw file contents are extracted strictly in-memory on the server and never stored on disk (Zero-PII policy).',
          style: AppTypography.caption,
        ),
      );
    }

    final direction = TextDirectionHelper.resolve(text);
    final sorted = List<DetectedSpan>.from(spans)
      ..sort((a, b) => a.start.compareTo(b.start));

    final inlineSpans = <InlineSpan>[];
    var cursor = 0;
    for (final span in sorted) {
      if (span.start < cursor ||
          span.start < 0 ||
          span.end > text.length ||
          span.end <= span.start) {
        continue;
      }
      if (span.start > cursor) {
        final plain = text.substring(cursor, span.start);
        inlineSpans.add(
          TextSpan(
            text: direction == TextDirection.rtl
                ? TextDirectionHelper.isolateMixedText(plain)
                : plain,
            style: AppTypography.bodyDocument,
          ),
        );
      }
      final rawToken = text.substring(span.start, span.end);
      inlineSpans.add(
        TextSpan(
          text: direction == TextDirection.rtl
              ? TextDirectionHelper.isolateLtr(rawToken)
              : rawToken,
          style: AppTypography.bodyDocument.copyWith(
            color: c.danger,
            backgroundColor: c.dangerSoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      cursor = span.end;
    }
    if (cursor < text.length) {
      final tail = text.substring(cursor);
      inlineSpans.add(
        TextSpan(
          text: direction == TextDirection.rtl
              ? TextDirectionHelper.isolateMixedText(tail)
              : tail,
          style: AppTypography.bodyDocument,
        ),
      );
    }

    return PrivagateSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.security_rounded, color: c.danger, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'RAM-Only Raw View (Screenshots Blocked)',
                  style: AppTypography.cardTitle.copyWith(color: c.danger),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Directionality(
            textDirection: direction,
            child: SelectableText.rich(
              TextSpan(children: inlineSpans),
              textAlign:
                  direction == TextDirection.rtl ? TextAlign.right : TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 6 — Digital Verification Certificate & Safe Export.
class ShieldCertificateView extends StatelessWidget {
  final ProtectionResult result;
  final ProtectionCertificate certificate;
  final LocalExportOutput? preparedExport;
  final CertificateReverifyStatus reverifyStatus;
  final VoidCallback? onReverifyCertificate;
  final VoidCallback onBackToEditor;
  final VoidCallback onOpenVault;
  final VoidCallback onProtectAnother;

  const ShieldCertificateView({
    super.key,
    required this.result,
    required this.certificate,
    this.preparedExport,
    this.reverifyStatus = CertificateReverifyStatus.idle,
    this.onReverifyCertificate,
    required this.onBackToEditor,
    required this.onOpenVault,
    required this.onProtectAnother,
  });

  Future<void> _copySafeText(BuildContext context) async {
    final c = context.privagateColors;
    unawaited(HapticFeedback.lightImpact());
    final textToCopy = preparedExport?.previewText ?? result.protectedText;
    await Clipboard.setData(ClipboardData(text: textToCopy));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('result.copiedSnackbar')),
          backgroundColor: c.verified,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _exportPreparedCopy(BuildContext context) async {
    final export = preparedExport;
    if (export == null) {
      await _showSafeExportSheet(context);
      return;
    }

    // Write prepared bytes to an isolated temp file inside `try/finally` and
    // scrub immediately after verification/preview so zero PII remains on disk.
    final tempPath = '${Directory.systemTemp.path}/${export.fullFilename}';
    try {
      await File(tempPath).writeAsBytes(export.bytes, flush: true);
      if (context.mounted) {
        await _showSafeExportSheet(context);
      }
    } finally {
      await TempFileScrubber.scrubIfTemporary(tempPath);
    }
  }

  Future<void> _showSafeExportSheet(BuildContext context) async {
    final c = context.privagateColors;
    final preview = preparedExport?.previewText ?? result.protectedText;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_rounded, color: c.verified, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        preparedExport?.fullFilename ??
                            context.tr('shield.shareSafe'),
                        style: AppTypography.cardTitle.copyWith(
                          color: c.primaryInk,
                          fontSize: 15.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${certificate.certId} • ${certificate.leaksRemaining} Leaks Remaining',
                  style: AppTypography.monoCode.copyWith(color: c.mutedInk),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.tokenBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.hairlineBorder),
                  ),
                  child: HighlightedProtectedText(text: preview),
                ),
                const SizedBox(height: 16),
                PrivagatePrimaryCta(
                  label: context.tr('result.copyForAi'),
                  icon: Icons.copy_rounded,
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await _copySafeText(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final isoTime = certificate.issuedAt.toIso8601String().split('.').first;
    final revealDuration =
        AppMotion.duration(context, AppMotion.certificateReveal);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: revealDuration,
      curve: AppMotion.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Digital Verification Certificate Card (always deep navy #102235)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.sovereignNavy,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.accentTeal.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.88, end: 1.0),
                      duration: revealDuration,
                      curve: AppMotion.easeOutCubic,
                      builder: (context, scale, iconChild) => Transform.scale(
                        scale: scale,
                        child: iconChild,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: c.verified.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.verified_user_rounded,
                          color: c.verified,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('shield.certHeading'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            certificate.certId,
                            style: TextStyle(
                              color: c.verified,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    SourceStatusBadge(source: result.source, compact: true),
                  ],
                ),
                const SizedBox(height: 16),
                _CertMetaRow(label: 'SHA-256', value: certificate.sha256Hash),
                const SizedBox(height: 6),
                _CertMetaRow(label: 'Timestamp', value: '${isoTime}Z'),
                const SizedBox(height: 6),
                _CertMetaRow(label: 'Engine', value: certificate.engineVersion),
                const SizedBox(height: 6),
                _CertMetaRow(
                  label: 'Policy Level',
                  value:
                      '${certificate.mode.label} • ${certificate.leaksRemaining} Leaks',
                ),
                const SizedBox(height: 6),
                _CertMetaRow(
                  label: 'Status',
                  value: switch (reverifyStatus) {
                    CertificateReverifyStatus.passed => 'Verified (SHA-256 Match)',
                    CertificateReverifyStatus.failed => 'Changed (Re-certify)',
                    CertificateReverifyStatus.idle => 'Issued',
                  },
                ),
                if (onReverifyCertificate != null) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: reverifyStatus == CertificateReverifyStatus.passed
                            ? AppColors.accentTeal
                            : reverifyStatus == CertificateReverifyStatus.failed
                                ? AppColors.riskCrimson
                                : Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                    onPressed: onReverifyCertificate,
                    icon: Icon(
                      reverifyStatus == CertificateReverifyStatus.passed
                          ? Icons.verified_rounded
                          : reverifyStatus == CertificateReverifyStatus.failed
                              ? Icons.error_outline_rounded
                              : Icons.verified_user_outlined,
                      size: 17,
                      color: reverifyStatus == CertificateReverifyStatus.passed
                          ? AppColors.accentTeal
                          : reverifyStatus == CertificateReverifyStatus.failed
                              ? const Color(0xFFF87171)
                              : Colors.white,
                    ),
                    label: Text(
                      reverifyStatus == CertificateReverifyStatus.passed
                          ? 'Integrity Verified'
                          : reverifyStatus == CertificateReverifyStatus.failed
                              ? 'Output Changed — Re-verify'
                              : 'Reverify protected output',
                    ),
                  ),
                ],
              ],
            ),
          ),

          // WhatsApp-style Document Attachment Card for prepared export
          if (preparedExport != null) ...[
            const SizedBox(height: 12),
            PrivagateSurfaceCard(
              onTap: () => _exportPreparedCopy(context),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.tokenBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.hairlineBorder),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      size: 22,
                      color: c.primaryInk,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preparedExport!.fullFilename,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${(preparedExport!.bytes.length / 1024).toStringAsFixed(1)} KB • Zero-PII Sealed',
                          style: AppTypography.tabularMeta,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.done_all_rounded, size: 18, color: c.verified),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),

          PrivagatePrimaryCta(
            label: context.tr('result.copyForAi'),
            icon: Icons.copy_rounded,
            onPressed: () => _copySafeText(context),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: onBackToEditor,
                icon: const Icon(Icons.edit_note_rounded, size: 17),
                label: Text(context.tr('shield.back')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _exportPreparedCopy(context),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(context.tr('shield.shareSafe')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenVault,
                  icon: const Icon(Icons.lock_clock_outlined, size: 17),
                  label: Text(
                    context.tr('shield.manageVault'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: onProtectAnother,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(
                    context.tr('shield.newDocument'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CertMetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _CertMetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 86,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniMetricChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniMetricChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.tokenBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.hairlineBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.primaryAction),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: c.primaryInk,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePrepComparisonCard extends StatelessWidget {
  final Uint8List initialPng;
  final Uint8List thresholdPng;

  const _ImagePrepComparisonCard({
    required this.initialPng,
    required this.thresholdPng,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.compare_rounded, size: 17, color: c.primaryAction),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Normalized PNG vs. Inverted Threshold',
                  style: AppTypography.cardTitle.copyWith(color: c.primaryInk),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        color: c.surfaceSoft,
                        child: Image.memory(initialPng, fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Initial PNG',
                      style: AppTypography.caption.copyWith(color: c.mutedInk),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        color: const Color(0xFF000000),
                        child: Image.memory(thresholdPng, fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Inverted threshold',
                      style: AppTypography.caption.copyWith(color: c.mutedInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _C4MetricsCard extends StatelessWidget {
  final ProtectionC4Metrics metrics;

  const _C4MetricsCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final items = [
      ('Precision', '${metrics.precision}%'),
      ('Recall', '${metrics.recall}%'),
      ('False positive', '${metrics.falsePositives}'),
      ('False negative', '${metrics.falseNegatives}'),
      ('Utility retained', '${metrics.utilityRetention}%'),
      ('Processing', '${metrics.processingTimeMs.toStringAsFixed(1)} ms'),
      ('Leakage check', metrics.leakagePassed ? 'Passed' : 'Failed'),
    ];

    return PrivagateSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 17, color: c.primaryAction),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'C4 Evaluation Metrics',
                  style: AppTypography.cardTitle.copyWith(color: c.primaryInk),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: metrics.leakagePassed ? c.verifiedSoft : c.dangerSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  metrics.leakagePassed ? 'Zero Leak' : 'Leak Flag',
                  style: TextStyle(
                    color: metrics.leakagePassed ? c.verified : c.danger,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((entry) {
              final isLeakCell = entry.$1 == 'Leakage check';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isLeakCell
                      ? (metrics.leakagePassed ? c.verifiedSoft : c.dangerSoft)
                      : c.surfaceSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.hairlineBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.$1,
                      style: TextStyle(
                        color: c.mutedInk,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.$2,
                      style: TextStyle(
                        color: isLeakCell
                            ? (metrics.leakagePassed ? c.verified : c.danger)
                            : c.primaryInk,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DestinationEnforcementCard extends StatelessWidget {
  final String selectedDestination;
  final DestinationTestStatus status;
  final ValueChanged<String>? onDestinationChanged;
  final VoidCallback onTestOriginal;
  final VoidCallback onTestProtected;

  const _DestinationEnforcementCard({
    required this.selectedDestination,
    required this.status,
    required this.onDestinationChanged,
    required this.onTestOriginal,
    required this.onTestProtected,
  });

  static const List<String> _destinations = [
    'ChatGPT Test',
    'External storage',
    'Test email',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.policy_outlined, size: 17, color: c.primaryAction),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test destination enforcement',
                      style: AppTypography.cardTitle.copyWith(color: c.primaryInk),
                    ),
                    Text(
                      'Static policy simulation — no external request',
                      style: AppTypography.caption.copyWith(color: c.mutedInk),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: switch (status) {
                    DestinationTestStatus.allowed => c.verifiedSoft,
                    DestinationTestStatus.blocked => c.dangerSoft,
                    DestinationTestStatus.idle => c.tokenBackground,
                  },
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  switch (status) {
                    DestinationTestStatus.allowed => 'Protected allowed',
                    DestinationTestStatus.blocked => 'Original blocked',
                    DestinationTestStatus.idle => 'Ready',
                  },
                  style: TextStyle(
                    color: switch (status) {
                      DestinationTestStatus.allowed => c.verified,
                      DestinationTestStatus.blocked => c.danger,
                      DestinationTestStatus.idle => c.mutedInk,
                    },
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _destinations.contains(selectedDestination)
                ? selectedDestination
                : _destinations.first,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: _destinations
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (value) {
              if (value != null) onDestinationChanged?.call(value);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTestOriginal,
                  icon: const Icon(Icons.lock_outline_rounded, size: 15),
                  label: const Text('Test original'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onTestProtected,
                  icon: const Icon(Icons.verified_user_outlined, size: 15),
                  label: const Text('Test protected'),
                ),
              ),
            ],
          ),
          if (status != DestinationTestStatus.idle) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: status == DestinationTestStatus.allowed
                    ? c.verifiedSoft
                    : c.dangerSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (status == DestinationTestStatus.allowed
                          ? c.verified
                          : c.danger)
                      .withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                status == DestinationTestStatus.allowed
                    ? '$selectedDestination accepted the protected copy. No external request sent.'
                    : '$selectedDestination rejected the unprotected copy. No external request sent.',
                style: TextStyle(
                  color: status == DestinationTestStatus.allowed
                      ? c.verified
                      : c.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
