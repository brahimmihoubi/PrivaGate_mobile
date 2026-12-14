import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Screen 7 — Evaluation & Utility Loss Lab (SRS FR-6 & Section 8.C).
class EvaluationLabPage extends StatefulWidget {
  const EvaluationLabPage({super.key});

  @override
  State<EvaluationLabPage> createState() => _EvaluationLabPageState();
}

class _EvaluationLabPageState extends State<EvaluationLabPage> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<EvaluationBloc>();
    if (bloc.state.report == null) {
      bloc.add(const EvaluationLoadRequested());
    }
    if (bloc.state.auditLogs.isEmpty) {
      bloc.add(const AuditLogsLoadRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EvaluationBloc, EvaluationState>(
      builder: (context, state) {
        if (state.isLoadingReport && state.report == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final report = state.report;
        if (report == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.errorMessage ?? 'Unable to load evaluation metrics.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.slateMuted),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context
                        .read<EvaluationBloc>()
                        .add(const EvaluationLoadRequested()),
                    child: const Text('Run Evaluation Benchmark'),
                  ),
                ],
              ),
            ),
          );
        }

        final utility = report.utilityLoss;

        return RefreshIndicator(
          onRefresh: () async {
            context.read<EvaluationBloc>().add(const EvaluationLoadRequested());
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Dataset Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Detection & Utility Loss Lab',
                              style: TextStyle(
                                color: AppColors.sovereignNavy,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SourceStatusBadge(source: report.source),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report.datasetVersion,
                        style: const TextStyle(
                          color: AppColors.slateMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2x2 KPI Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.75,
                children: [
                  _EvalKpiCard(
                    label: 'Macro Recall',
                    value: '${(report.macroRecall * 100).toStringAsFixed(0)}%',
                    accent: AppColors.safeEmerald,
                    icon: Icons.track_changes_rounded,
                  ),
                  _EvalKpiCard(
                    label: 'Macro Precision',
                    value:
                        '${(report.macroPrecision * 100).toStringAsFixed(0)}%',
                    accent: AppColors.protectionCobalt,
                    icon: Icons.verified_rounded,
                  ),
                  _EvalKpiCard(
                    label: 'Balanced Utility',
                    value:
                        '${utility.balancedProtectedPct.toStringAsFixed(0)}%',
                    accent: AppColors.safeEmerald,
                    icon: Icons.auto_graph_rounded,
                  ),
                  _EvalKpiCard(
                    label: 'Strict Over-Mask',
                    value:
                        '${utility.strictOvermaskedPct.toStringAsFixed(0)}%',
                    accent: AppColors.riskCrimson,
                    icon: Icons.trending_down_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4-Field Deterministic Utility Loss Comparison Bars
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '4-Field Utility Retention Comparison',
                        style: TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        utility.rubric,
                        style: const TextStyle(
                          color: AppColors.slateMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _UtilityBarRow(
                        label: 'Original Synthetic (Baseline)',
                        percent: utility.originalSyntheticPct,
                        color: AppColors.sovereignNavy,
                      ),
                      const SizedBox(height: 10),
                      _UtilityBarRow(
                        label: 'Balanced Protected (HimayaGate)',
                        percent: utility.balancedProtectedPct,
                        color: AppColors.safeEmerald,
                      ),
                      const SizedBox(height: 10),
                      _UtilityBarRow(
                        label: 'Strict Over-Masked (Naive)',
                        percent: utility.strictOvermaskedPct,
                        color: AppColors.riskCrimson,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Per-Entity Accuracy Cards
              const Text(
                'Per-Entity Detection Accuracy',
                style: TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...report.byEntity.map((metric) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  metric.type,
                                  style: const TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'TP: ${metric.tp} • FP: ${metric.fp} • FN: ${metric.fn}',
                                  style: const TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _SmallStat(
                            label: 'P',
                            value:
                                '${(metric.precision * 100).toStringAsFixed(0)}%',
                          ),
                          const SizedBox(width: 8),
                          _SmallStat(
                            label: 'R',
                            value: '${(metric.recall * 100).toStringAsFixed(0)}%',
                          ),
                          const SizedBox(width: 8),
                          _SmallStat(
                            label: 'F1',
                            value: '${(metric.f1 * 100).toStringAsFixed(0)}%',
                            highlight: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),

              // Open Screen 8: Zero-Leakage Audit Proof
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<EvaluationBloc>(),
                        child: const AuditLogProofPage(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.fact_check_rounded, size: 19),
                label: const Text('Verify Zero-PII Audit Logs'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _EvalKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  const _EvalKpiCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UtilityBarRow extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;

  const _UtilityBarRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.slateInk,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.slateBorder,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SmallStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.protectionCobaltSoft
            : AppColors.slateSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.slateMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight
                  ? AppColors.protectionCobalt
                  : AppColors.sovereignNavy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
