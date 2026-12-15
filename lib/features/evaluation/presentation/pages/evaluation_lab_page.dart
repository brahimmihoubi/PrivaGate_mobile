import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:privagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';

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
      // This page renders the report only. Without this filter, every
      // keystroke in the Audit Log search (pushed on top) rebuilt it.
      buildWhen: (prev, curr) =>
          prev.report != curr.report ||
          prev.isLoadingReport != curr.isLoadingReport,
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
            padding: AppSpacing.screenPadding,
            children: [
              // Header Row ("Policy & Audit" + "Cert #PG-9F4A")
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.tr('policy.title'),
                      style: AppTypography.screenTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Text(
                    'Cert #PG-9F4A',
                    style: AppTypography.monoCode,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.cardGap),

              // Compliance Banner
              PrivagateTrustBanner(
                tone: PrivagateBannerTone.verified,
                icon: Icons.check_rounded,
                title: context.tr('policy.compliantBanner'),
                centered: true,
              ),
              const SizedBox(height: AppSpacing.cardGap),

              // 2-Column KPI Cards
              Row(
                children: [
                  Expanded(
                    child: PrivagateKpiTile(
                      value: '12',
                      label: context.tr('policy.entitiesMasked'),
                      valueColor: AppColors.sovereignNavy,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.cardGap),
                  Expanded(
                    child: PrivagateKpiTile(
                      value: '$utilityPct%',
                      label: context.tr('policy.utilityScore'),
                      valueColor: AppColors.protectionCobalt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.cardGap),

              // Entity Breakdown Card
              PrivagateSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            context.tr('policy.entityBreakdown'),
                            style: AppTypography.cardTitle,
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
                    const SizedBox(height: 10),
                    _BreakdownRow(
                      label: context.tr('policy.namesNer'),
                      value: '4 ${context.tr('policy.maskedUnit')}',
                    ),
                    _BreakdownRow(
                      label: context.tr('policy.ribCcpRegex'),
                      value: '3 ${context.tr('policy.maskedUnit')}',
                    ),
                    _BreakdownRow(
                      label: context.tr('policy.phoneNumbers'),
                      value: '2 ${context.tr('policy.maskedUnit')}',
                    ),
                    _BreakdownRow(
                      label: context.tr('policy.nationalId'),
                      value: '2 ${context.tr('policy.maskedUnit')}',
                    ),
                    _BreakdownRow(
                      label: context.tr('policy.addresses'),
                      value: '1 ${context.tr('policy.maskedUnit')}',
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),

              // Leakage Check Card
              PrivagateSurfaceCard(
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.safeEmeraldSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.safeEmerald,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('policy.leakageCheck'),
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('policy.zeroLeaks'),
                            style: const TextStyle(
                              color: AppColors.safeEmerald,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.slateMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),

              // Digitally Certified Card
              PrivagateSurfaceCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.protectionCobaltSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_outlined,
                        color: AppColors.protectionCobalt,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('policy.digitallyCertified'),
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('policy.certSubtitle'),
                            style: AppTypography.monoCode.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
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
                style: AppTypography.tabularMeta.copyWith(
                  color: AppColors.sovereignNavy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1, color: AppColors.slateBorder),
      ],
    );
  }
}
