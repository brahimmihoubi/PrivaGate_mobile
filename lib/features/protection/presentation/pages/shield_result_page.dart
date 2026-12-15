import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_app_bar.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/diff_inspector_page.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/entity_badge_chip.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/highlighted_protected_text.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

class ShieldResultPage extends StatelessWidget {
  final AuthUser user;

  const ShieldResultPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProtectionBloc, ProtectionState>(
      listenWhen: (prev, curr) =>
          (prev.infoBanner != curr.infoBanner && curr.infoBanner != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.infoBanner != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.infoBanner!),
              backgroundColor: AppColors.safeEmerald,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.riskCrimson,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final result = state.result;
        if (result == null) {
          return Scaffold(
            appBar: PrivagateAppBar(
              showBackButton: true,
              title: context.tr('result.title'),
            ),
            body: const Center(child: Text('No protection result available.')),
          );
        }

        final displayText =
            (state.showStrictPreview && result.strictOvermaskedText != null)
                ? result.strictOvermaskedText!
                : result.protectedText;

        final verifiedTypes = <String>{
          for (final span in result.spans)
            if (span.checksumValid == true) span.type,
        };

        return Scaffold(
          appBar: PrivagateAppBar(
            showBackButton: true,
            title: context.tr('result.title'),
            trailing: SourceStatusBadge(source: result.source),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Live Dashboard Sync Banner (SRS Section 9)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sovereignNavy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_done_rounded,
                          color: AppColors.safeEmerald,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            result.isLive
                                ? 'Synced to ${user.institutionCode} Oversight Console • Zero Raw PII stored'
                                : 'Simulated Demo Mode (${user.institutionCode}) • Zero Raw PII stored',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Telemetry Pills Row (Latency, Masked Count, Language, Mode)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetricPill(
                        icon: Icons.bolt_rounded,
                        label: '${result.latencyMs.toStringAsFixed(1)} ms',
                        color: AppColors.safeEmerald,
                      ),
                      _MetricPill(
                        icon: Icons.shield_rounded,
                        label: '${result.totalEntitiesMasked} entities shielded',
                        color: AppColors.protectionCobalt,
                      ),
                      _MetricPill(
                        icon: Icons.translate_rounded,
                        label: 'Lang: ${result.languageDetected.toUpperCase()}',
                        color: AppColors.sovereignNavy,
                      ),
                      _MetricPill(
                        icon: Icons.tune_rounded,
                        label: result.mode.label,
                        color: AppColors.slateMuted,
                      ),
                    ],
                  ),
                  if (result.sourceFileName != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          size: 16,
                          color: AppColors.slateMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Extracted in-memory from: ${result.sourceFileName}',
                            style: const TextStyle(
                              color: AppColors.slateMuted,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Over-Masking Warnings Alert (when in Strict mode)
                  if (result.overMaskingWarnings.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.riskCrimsonSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.riskCrimson.withValues(alpha: 0.35),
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
                                'Over-Masking Utility Loss Warning',
                                style: TextStyle(
                                  color: AppColors.riskCrimson,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (final warning in result.overMaskingWarnings)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                '• $warning',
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

                  // Protected Output Card with Balanced vs Strict Diff Toggle
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                state.showStrictPreview
                                    ? context.tr('result.strictDiffTitle')
                                    : context.tr('result.safeTextTitle'),
                                style: const TextStyle(
                                  color: AppColors.sovereignNavy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (result.strictOvermaskedText != null &&
                                  result.strictOvermaskedText !=
                                      result.protectedText)
                                TextButton(
                                  onPressed: () {
                                    context.read<ProtectionBloc>().add(
                                          ProtectionStrictPreviewToggled(
                                            !state.showStrictPreview,
                                          ),
                                        );
                                  },
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: Text(
                                    state.showStrictPreview
                                        ? context.tr('result.showBalanced')
                                        : context.tr('result.compareStrict'),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                          const Divider(height: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey(displayText),
                              child: HighlightedProtectedText(text: displayText),
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () async {
                              unawaited(HapticFeedback.lightImpact());
                              await Clipboard.setData(
                                ClipboardData(text: displayText),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Protected text copied to clipboard — safe to paste into AI tools.',
                                    ),
                                    backgroundColor: AppColors.safeEmerald,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: Text(context.tr('result.copyForAi')),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DiffInspectorPage(
                                    result: result,
                                    originalText: state.lastOriginalText,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.compare_arrows_rounded,
                              size: 18,
                            ),
                            label: Text(context.tr('result.inspectDiff')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Detected Entities Breakdown
                  if (result.countsByType.isNotEmpty) ...[
                    const Text(
                      'Shielded Entities (Canonical Pseudonymization)',
                      style: TextStyle(
                        color: AppColors.sovereignNavy,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: result.countsByType.entries.map((entry) {
                        return EntityBadgeChip(
                          entityType: entry.key,
                          count: entry.value,
                          checksumVerified: verifiedTypes.contains(entry.key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Preserved Banking Context (Utility Retention)
                  if (result.preservedContext.isNotEmpty) ...[
                    const Text(
                      'Preserved Operational Context (Utility Retained)',
                      style: TextStyle(
                        color: AppColors.sovereignNavy,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: result.preservedContext.map((item) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.safeEmeraldSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.safeEmerald.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            item,
                            style: const TextStyle(
                              color: AppColors.sovereignNavy,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Ephemeral RAM Vault Controls (Rehydrate & Purge)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                state.vaultPurged
                                    ? Icons.delete_forever_rounded
                                    : Icons.memory_rounded,
                                color: state.vaultPurged
                                    ? AppColors.slateMuted
                                    : AppColors.protectionCobalt,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.vaultPurged
                                      ? 'RAM Vault Purged'
                                      : 'Ephemeral RAM Vault (15m TTL)',
                                  style: const TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                result.requestId,
                                style: const TextStyle(
                                  color: AppColors.slateMuted,
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed:
                                      (state.isVaultBusy || state.vaultPurged)
                                          ? null
                                          : () {
                                              context
                                                  .read<ProtectionBloc>()
                                                  .add(
                                                    const ProtectionRehydrateRequested(),
                                                  );
                                            },
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Rehydrate Locally'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed:
                                      (state.isVaultBusy || state.vaultPurged)
                                          ? null
                                          : () {
                                              HapticFeedback.lightImpact();
                                              context
                                                  .read<ProtectionBloc>()
                                                  .add(
                                                    const ProtectionPurgeVaultRequested(),
                                                  );
                                            },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.riskCrimson,
                                    side: BorderSide(
                                      color: AppColors.riskCrimson
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Purge Vault'),
                                ),
                              ),
                            ],
                          ),
                          if (state.rehydrateResult != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.slateSurface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.slateBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Locally Rehydrated (${state.rehydrateResult!.tokensRestored} tokens restored):',
                                    style: const TextStyle(
                                      color: AppColors.slateMuted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Directionality(
                                    textDirection: TextDirectionHelper.resolve(
                                      state.rehydrateResult!.restoredText,
                                    ),
                                    child: SelectableText(
                                      state.rehydrateResult!.restoredText,
                                      style: const TextStyle(
                                        color: AppColors.slateInk,
                                        fontSize: 13.5,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetricPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.slateInk,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
