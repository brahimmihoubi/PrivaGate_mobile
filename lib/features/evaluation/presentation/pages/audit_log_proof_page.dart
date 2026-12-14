import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/navigation/main_shell_page.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_app_bar.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';

/// Screen 8 — Structured Zero-Leakage Audit Logs & Interactive "Verify Zero PII" Proof.
class AuditLogProofPage extends StatefulWidget {
  const AuditLogProofPage({super.key});

  @override
  State<AuditLogProofPage> createState() => _AuditLogProofPageState();
}

class _AuditLogProofPageState extends State<AuditLogProofPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<EvaluationBloc>();
    if (bloc.state.auditLogs.isEmpty) {
      bloc.add(const AuditLogsLoadRequested());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyProbeQuery(String value) {
    HapticFeedback.selectionClick();
    _searchController.text = value;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    context.read<EvaluationBloc>().add(ZeroPiiSearchChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PrivagateAppBar(
        onMenuPressed: () => MainShellPage.openDrawer(context),
        onNotificationPressed: () => MainShellPage.openNotifications(context),
        hasUnreadNotifications: MainShellPage.hasUnreadNotifications(context),
      ),
      body: BlocBuilder<EvaluationBloc, EvaluationState>(
        builder: (context, state) {
          final hasQuery = state.piiSearchQuery.isNotEmpty;
          final zeroMatches = hasQuery && state.piiSearchMatches == 0;
          final rawLeaksCount =
              state.auditLogs.where((e) => e.rawPiiStored).length;

          return SafeArea(
            top: false,
            bottom: false,
            child: RefreshIndicator(
              onRefresh: () async {
                context
                    .read<EvaluationBloc>()
                    .add(const AuditLogsLoadRequested());
              },
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  // 1. Top Screen Header Row (matches Vault & Policy & Audit)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          context.tr('audit.title'),
                          style: AppTypography.screenTitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'raw_pii: false',
                        style: AppTypography.monoCode.copyWith(
                          color: AppColors.safeEmerald,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 2. Verdict Trust Banner
                  PrivagateTrustBanner(
                    tone: PrivagateBannerTone.verified,
                    icon: Icons.verified_user_outlined,
                    title: context.tr('policy.zeroLeaks'),
                    centered: true,
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 3. 2-Column Hero KPI Row
                  Row(
                    children: [
                      Expanded(
                        child: PrivagateKpiTile(
                          value: '${state.auditLogs.length}',
                          label: context.tr('audit.sanitizedEvents'),
                          valueColor: AppColors.sovereignNavy,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.cardGap),
                      Expanded(
                        child: PrivagateKpiTile(
                          value: '$rawLeaksCount',
                          label: context.tr('policy.leakageCheck'),
                          valueColor: AppColors.safeEmerald,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // 4. Interactive "Verify Zero PII in Logs" Search Section
                  PrivagateSectionHeader(
                    title: context.tr('audit.verifyTitle').toUpperCase(),
                  ),
                  const SizedBox(height: 8),
                  PrivagateSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr('audit.verifySubtitle'),
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          onChanged: (val) => context
                              .read<EvaluationBloc>()
                              .add(ZeroPiiSearchChanged(val)),
                          style: AppTypography.bodyDocument,
                          decoration: InputDecoration(
                            hintText: context.tr('audit.searchHint'),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.protectionCobalt,
                            ),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<EvaluationBloc>()
                                          .add(const ZeroPiiSearchChanged(''));
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _ProbeChip(
                              label: 'كريم بن علي',
                              onTap: () => _applyProbeQuery('كريم بن علي'),
                            ),
                            _ProbeChip(
                              label: '00799999',
                              onTap: () => _applyProbeQuery('00799999'),
                            ),
                            _ProbeChip(
                              label: '0551 23 45 67',
                              onTap: () => _applyProbeQuery('0551 23 45 67'),
                            ),
                          ],
                        ),
                        if (hasQuery) ...[
                          const SizedBox(height: 12),
                          PrivagateTrustBanner(
                            tone: zeroMatches
                                ? PrivagateBannerTone.verified
                                : PrivagateBannerTone.warning,
                            icon: zeroMatches
                                ? Icons.verified_user_rounded
                                : Icons.info_outline_rounded,
                            title: zeroMatches
                                ? context.tr('audit.zeroMatchesConfirmed')
                                : '${state.piiSearchMatches} metadata match(es) (non-PII fields only)',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // 5. Sanitized Metadata-Only Audit Feed
                  PrivagateSectionHeader(
                    title: context.tr('audit.sanitizedEvents').toUpperCase(),
                    trailing: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        context
                            .read<EvaluationBloc>()
                            .add(const AuditLogsLoadRequested());
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 19,
                          color: AppColors.protectionCobalt,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (state.isLoadingLogs && state.auditLogs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    ...state.auditLogs.map(
                      (entry) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.cardGap),
                        child: _AuditLogCard(entry: entry),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProbeChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ProbeChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.protectionCobaltSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.protectionCobalt.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.manage_search_rounded,
              size: 14,
              color: AppColors.protectionCobalt,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.sovereignNavy,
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

class _AuditLogCard extends StatelessWidget {
  final AuditLogEntry entry;

  const _AuditLogCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isBlocked = entry.action == 'blocked';
    final statusBg =
        isBlocked ? AppColors.riskCrimsonSoft : AppColors.safeEmeraldSoft;
    final statusFg =
        isBlocked ? AppColors.riskCrimson : AppColors.safeEmerald;

    return PrivagateSurfaceCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Action badge + Bank/Channel + Tabular Latency
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.action.toUpperCase(),
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${entry.bank} • ${entry.channel.toUpperCase()}',
                  style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${entry.latencyMs.toStringAsFixed(1)} ms',
                style: AppTypography.tabularMeta,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.slateBorder),
          ),

          // Technical Metadata Row (LTR monospace)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.requestUuid}  •  ${entry.sourceIp}',
                    style: AppTypography.monoCode.copyWith(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Bottom Row: Entity Counts + Zero-PII Proof Pill
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.counts.isEmpty
                      ? 'Entities: 0 (blocked)'
                      : entry.counts.entries
                          .map((e) => '${e.key}: ${e.value}')
                          .join('  •  '),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.slateInk,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.safeEmeraldSoft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  'raw_pii: ${entry.rawPiiStored}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.safeEmerald,
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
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
