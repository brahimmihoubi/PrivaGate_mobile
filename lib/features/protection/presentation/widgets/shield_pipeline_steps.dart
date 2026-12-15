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
import 'package:privagate_mobile/features/protection/presentation/widgets/entity_badge_chip.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Step 3 — Live 4-stage Multi-Layer Engine pipeline with staggered checkmarks.
class ShieldEnginePipelineView extends StatelessWidget {
  final int activeStage; // 1..4
  final ProtectionMode mode;

  const ShieldEnginePipelineView({
    super.key,
    required this.activeStage,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final stages = [
      (1, context.tr('shield.engineStage1'), Icons.document_scanner_outlined),
      (2, context.tr('shield.engineStage2'), Icons.radar_rounded),
      (3, context.tr('shield.engineStage3'), Icons.lock_outline_rounded),
      (4, context.tr('shield.engineStage4'), Icons.verified_user_outlined),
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
                  color: c.tokenBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.hairlineBorder),
                ),
                child: Icon(Icons.shield_rounded, color: c.primaryInk, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('shield.step3Title'),
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${mode.label} • Zero-PII RAM Pipeline',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final stage in stages) ...[
            _EngineStageTile(
              stageNumber: stage.$1,
              label: stage.$2,
              icon: stage.$3,
              currentStage: activeStage,
            ),
            if (stage.$1 < 4) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _EngineStageTile extends StatelessWidget {
  final int stageNumber;
  final String label;
  final IconData icon;
  final int currentStage;

  const _EngineStageTile({
    required this.stageNumber,
    required this.label,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: done
            ? c.verifiedSoft
            : (running ? c.tokenBackground : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: done
              ? c.verified.withValues(alpha: 0.45)
              : (running ? c.primaryInk : c.hairlineBorder),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: done ? c.verified : (running ? c.primaryInk : c.mutedInk),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$stageNumber. $label',
              style: TextStyle(
                color: done || running ? c.primaryInk : c.mutedInk,
                fontSize: 13,
                fontWeight: done || running ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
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
                          color: c.primaryInk,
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
        const SizedBox(height: 16),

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
  final VoidCallback onBackToEditor;
  final VoidCallback onOpenVault;
  final VoidCallback onProtectAnother;

  const ShieldCertificateView({
    super.key,
    required this.result,
    required this.certificate,
    this.preparedExport,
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
      backgroundColor: Colors.white,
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
                        style: AppTypography.cardTitle.copyWith(fontSize: 15.5),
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
          // Digital Verification Certificate Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: c.primaryInk,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.verified.withValues(alpha: 0.45)),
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
          Icon(icon, size: 13, color: c.primaryInk),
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
