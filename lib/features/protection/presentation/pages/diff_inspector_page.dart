import 'package:flutter/material.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/detected_span.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/entity_badge_chip.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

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
      appBar: AppBar(
        title: const Text('Mask / See Diff Inspector'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: SourceStatusBadge(source: result.source)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Segmented Control
              SegmentedButton<_DiffViewTab>(
                segments: const [
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.beforeRaw,
                    label: Text('Before (Raw)'),
                    icon: Icon(Icons.visibility_outlined, size: 17),
                  ),
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.afterMasked,
                    label: Text('After (Masked)'),
                    icon: Icon(Icons.shield_outlined, size: 17),
                  ),
                  ButtonSegment<_DiffViewTab>(
                    value: _DiffViewTab.entityBreakdown,
                    label: Text('Entities'),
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
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.safeEmerald,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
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
        inlineSpans.add(
          TextSpan(
            text: text.substring(cursor, span.start),
            style: const TextStyle(
              color: AppColors.slateInk,
              fontSize: 14.5,
              height: 1.65,
            ),
          ),
        );
      }
      final color = EntityBadgeChip.colorForType(span.type);
      inlineSpans.add(
        TextSpan(
          text: text.substring(span.start, span.end),
          style: TextStyle(
            color: AppColors.riskCrimson,
            backgroundColor: color.withValues(alpha: 0.14),
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            height: 1.65,
          ),
        ),
      );
      cursor = span.end;
    }
    if (cursor < text.length) {
      inlineSpans.add(
        TextSpan(
          text: text.substring(cursor),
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

    return Column(
      children: spans.map((span) {
        final color = EntityBadgeChip.colorForType(span.type);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              leading: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  span.type,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(
                span.placeholder,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.sovereignNavy,
                ),
              ),
              subtitle: Text(
                'Span offsets: [${span.start}..${span.end}]',
                style: const TextStyle(
                  color: AppColors.slateMuted,
                  fontSize: 12,
                ),
              ),
              trailing: span.checksumValid == true
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.safeEmeraldSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.safeEmerald,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _checksumLabel(span.type),
                            style: const TextStyle(
                              color: AppColors.safeEmerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const Text(
                      'Contextual',
                      style: TextStyle(
                        color: AppColors.slateMuted,
                        fontSize: 11.5,
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
