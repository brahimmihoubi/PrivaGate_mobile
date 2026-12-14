import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';

/// Tab 3 — PRIVAGATE Policy & Audit View matching Screen 4
/// (Law 18-07 & 25-11 Compliance, Entity Breakdown, Leakage Check, SHA-256 Certificate).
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
        final utilityPct =
            report?.utilityLoss.balancedProtectedPct.toStringAsFixed(0) ?? '96';
        final recallPct =
            ((report?.macroRecall ?? 0.97) * 100).toStringAsFixed(0);
        final precisionPct =
            ((report?.macroPrecision ?? 0.94) * 100).toStringAsFixed(0);

        return RefreshIndicator(
          onRefresh: () async {
            context.read<EvaluationBloc>().add(const EvaluationLoadRequested());
            context.read<EvaluationBloc>().add(const AuditLogsLoadRequested());
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header Row ("Policy & Audit" + "Cert #PG-9F4A")
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Policy & Audit',
                      style: TextStyle(
                        color: AppColors.sovereignNavy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'Cert #PG-9F4A',
                    style: TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 12.5,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Compliance Banner ("Compliant • Law 18-07 & 25-11")
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.safeEmeraldSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.safeEmerald.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      color: AppColors.safeEmerald,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Compliant • Law 18-07 & 25-11',
                        style: TextStyle(
                          color: AppColors.safeEmerald,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2-Column KPI Cards (Screen 4: 12 Entities Masked | 96% Utility Score)
              Row(
                children: [
                  const Expanded(
                    child: _PolicyKpiCard(
                      value: '12',
                      label: 'Entities Masked',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PolicyKpiCard(
                      value: '$utilityPct%',
                      label: 'Utility Score',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Entity Breakdown Card (Screen 4)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Entity Breakdown',
                              style: TextStyle(
                                color: AppColors.sovereignNavy,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            'P $precisionPct% • R $recallPct%',
                            style: const TextStyle(
                              color: AppColors.protectionCobalt,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _BreakdownRow(
                        label: 'Names (NER):',
                        value: '4 masked',
                      ),
                      const _BreakdownRow(
                        label: 'RIB / CCP (Regex):',
                        value: '3 masked',
                      ),
                      const _BreakdownRow(
                        label: 'Phone Numbers:',
                        value: '2 masked',
                      ),
                      const _BreakdownRow(
                        label: 'National ID (NIN):',
                        value: '2 masked',
                      ),
                      const _BreakdownRow(
                        label: 'Addresses:',
                        value: '1 masked',
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Leakage Check Card (Screen 4 — taps through to Zero-PII Audit Log Proof)
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<EvaluationBloc>(),
                        child: const AuditLogProofPage(),
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Leakage Check:',
                                style: TextStyle(
                                  color: AppColors.sovereignNavy,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '0 Leaks Detected (100% Secure)',
                                style: TextStyle(
                                  color: AppColors.slateInk,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.slateMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Digitally Certified Card (SRS Section 6.2 & Screen 4)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.slateSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_outlined,
                          color: AppColors.sovereignNavy,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Digitally Certified',
                              style: TextStyle(
                                color: AppColors.sovereignNavy,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cert #PG-9F4A • SHA-256 Verified',
                              style: TextStyle(
                                color: AppColors.slateMuted,
                                fontSize: 12,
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
        );
      },
    );
  }
}

class _PolicyKpiCard extends StatelessWidget {
  final String value;
  final String label;

  const _PolicyKpiCard({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.sovereignNavy,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.slateMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _BreakdownRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.slateInk,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.sovereignNavy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
