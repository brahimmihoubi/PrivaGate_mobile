import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_app_bar.dart';
import 'package:privagate_mobile/features/protection/domain/entities/detected_span.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

enum _DiffViewTab { beforeRaw, afterMasked, entityBreakdown }

/// Screen 6 — Full `Mask / See` Diff Inspector & Checksum Verification.
class DiffInspectorPage extends StatefulWidget {
  final ProtectionResult result;
  final String? originalText;

  const DiffInspectorPage({
    super.key,
    required this.result,
    this.originalText,
  });

  @override
  State<DiffInspectorPage> createState() => _DiffInspectorPageState();
}

class _DiffInspectorPageState extends State<DiffInspectorPage> {
  _DiffViewTab _activeTab = _DiffViewTab.afterMasked;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;

    return Scaffold(
      appBar: PrivagateAppBar(
        showBackButton: true,
        title: 'Mask / See Diff Inspector',
        trailing: SourceStatusBadge(source: result.source),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Segmented Control — concise single-line labels with FittedBox
              SegmentedButton<_DiffViewTab>(
                segments: const [
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.beforeRaw,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Raw', maxLines: 1, softWrap: false),
                    ),
                    icon: Icon(Icons.visibility_outlined, size: 17),
                  ),
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.afterMasked,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Protected', maxLines: 1, softWrap: false),
                    ),
                    icon: Icon(Icons.shield_outlined, size: 17),
                  ),
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.entityBreakdown,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Entities', maxLines: 1, softWrap: false),
                    ),
                    icon: Icon(Icons.list_alt_rounded, size: 17),
                  ),
                ],
                selected: {_activeTab},
                onSelectionChanged: (sel) =>
                    setState(() => _activeTab = sel.first),
              ),
              const SizedBox(height: 16),

              // Over-Masking Warnings (Strict mode)
              if (result.overMaskingWarnings.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.riskCrimsonSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.riskCrimson.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.riskCrimson,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Over-Masking Warnings Detected',
                            style: TextStyle(
                              color: AppColors.riskCrimson,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final w in result.overMaskingWarnings)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '• $w',
                            style: const TextStyle(
                              color: AppColors.slateInk,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Animated Content Panel
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _buildTabBody(result),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBody(ProtectionResult result) {
    switch (_activeTab) {
      case _DiffViewTab.beforeRaw:
        return _BeforeRawCard(
          key: const ValueKey('before'),
          originalText: widget.originalText,
          spans: result.spans,
        );
      case _DiffViewTab.afterMasked:
        return Card(
          key: const ValueKey('after'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.safeEmerald,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pseudonymized Output (Canonical Placeholders)',
                        style: TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),
                HighlightedProtectedText(text: result.protectedText),
                if (result.strictOvermaskedText != null &&
                    result.strictOvermaskedText != result.protectedText) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warningAmberSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.warningAmber.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Strict Over-Mask Comparison (Utility Loss Preview)',
                          style: TextStyle(
                            color: AppColors.warningAmber,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        HighlightedProtectedText(
                          text: result.strictOvermaskedText!,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      case _DiffViewTab.entityBreakdown:
        return _EntityBreakdownList(
          key: const ValueKey('entities'),
          spans: result.spans,
        );
    }
  }
}

class _BeforeRawCard extends StatelessWidget {
  final String? originalText;
  final List<DetectedSpan> spans;

  const _BeforeRawCard({
    super.key,
    required this.originalText,
    required this.spans,
  });

  @override
  Widget build(BuildContext context) {
    final text = originalText;
    if (text == null || text.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Raw file contents are extracted strictly in-memory on the server and never returned to the mobile device (Zero-PII policy).',
            style: TextStyle(color: AppColors.slateMuted, fontSize: 13),
          ),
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
            style: const TextStyle(
              color: AppColors.slateInk,
              fontSize: 14.5,
              height: 1.65,
            ),
          ),
        );
      }
      final rawSpan = text.substring(span.start, span.end);
      inlineSpans.add(
        TextSpan(
          text: direction == TextDirection.rtl
              ? TextDirectionHelper.isolateLtr(rawSpan)
              : rawSpan,
          style: TextStyle(
            color: AppColors.riskCrimson,
            backgroundColor: AppColors.riskCrimson.withValues(alpha: 0.10),
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            height: 1.65,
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
          style: const TextStyle(
            color: AppColors.slateInk,
            fontSize: 14.5,
            height: 1.65,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.visibility_rounded,
                  color: AppColors.riskCrimson,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Original Input (Sensitive Spans Highlighted — RAM Only)',
                    style: TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            Directionality(
              textDirection: direction,
              child: SelectableText.rich(
                TextSpan(children: inlineSpans),
                textAlign: direction == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntityBreakdownList extends StatelessWidget {
  final List<DetectedSpan> spans;

  const _EntityBreakdownList({super.key, required this.spans});

  String _checksumLabel(String type) {
    switch (type.toUpperCase()) {
      case 'RIB':
      case 'RIP':
        return 'Mod-97 Verified';
      case 'CARD':
        return 'Luhn Verified';
      default:
        return 'Format Verified';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (spans.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No sensitive spans detected in this payload.',
            style: TextStyle(color: AppColors.slateMuted),
          ),
        ),
      );
    }

    final c = context.privagateColors;

    return Column(
      children: spans.map((span) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  IntrinsicWidth(
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 74),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.tokenBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.hairlineBorder),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        span.type,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: c.tokenForeground,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          span.placeholder,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: c.primaryInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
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
                            style: TextStyle(
                              fontFamily: 'monospace',
                              color: c.mutedInk,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (span.checksumValid == true)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.verifiedSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: c.verified.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: c.verified,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _checksumLabel(span.type),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: c.verified,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'Contextual',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: c.mutedInk,
                        fontSize: 11.5,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
