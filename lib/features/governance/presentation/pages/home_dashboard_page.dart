import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_event.dart';
import 'package:himayagate_mobile/features/governance/presentation/bloc/governance_state.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:himayagate_mobile/features/protection/presentation/pages/vault_session_page.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Screen 3 — Command Overview Dashboard (Tab 1 of MainShellPage).
class HomeDashboardPage extends StatefulWidget {
  final AuthUser user;
  final ValueChanged<int> onNavigateTab;

  const HomeDashboardPage({
    super.key,
    required this.user,
    required this.onNavigateTab,
  });

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  @override
  void initState() {
    super.initState();
    final govBloc = context.read<GovernanceBloc>();
    if (govBloc.state.telemetry == null) {
      govBloc.add(const GovernanceTelemetryRequested());
    }
    final evalBloc = context.read<EvaluationBloc>();
    if (evalBloc.state.auditLogs.isEmpty) {
      evalBloc.add(const AuditLogsLoadRequested());
    }
  }

  String _formatCount(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k';
    }
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<GovernanceBloc>()
            .add(const GovernanceTelemetryRequested());
        context.read<EvaluationBloc>().add(const AuditLogsLoadRequested());
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sovereign Navy Header Card
          BlocBuilder<GovernanceBloc, GovernanceState>(
            builder: (context, govState) {
              final enabled = govState.telemetry?.protectionEnabled ?? true;
              final source = govState.telemetry?.source;

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.sovereignNavy,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.protectionCobalt
                                .withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.protectionCobalt
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            widget.user.institutionCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          'IP DZ: ${widget.user.ipRange}',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (source != null) SourceStatusBadge(source: source),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.user.institutionName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          enabled
                              ? Icons.verified_user_rounded
                              : Icons.gpp_bad_rounded,
                          color: enabled
                              ? AppColors.safeEmerald
                              : AppColors.riskCrimson,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            enabled
                                ? 'ACTIVE — Law 18-07 (ANPDP) Compliant'
                                : 'GATEWAY OFF — Oversight Kill-Switch Active',
                            style: TextStyle(
                              color: enabled
                                  ? AppColors.safeEmerald
                                  : AppColors.riskCrimson,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // 2x2 KPI Grid
          BlocBuilder<GovernanceBloc, GovernanceState>(
            builder: (context, govState) {
              final summary = govState.telemetry?.summary;
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.7,
                children: [
                  _DashboardKpiCard(
                    label: 'Requests Today',
                    value: summary != null
                        ? _formatCount(summary.requestsToday)
                        : '—',
                    accent: AppColors.protectionCobalt,
                    icon: Icons.swap_horiz_rounded,
                  ),
                  _DashboardKpiCard(
                    label: 'Entities Shielded',
                    value: summary != null
                        ? _formatCount(summary.entitiesShieldedToday)
                        : '—',
                    accent: AppColors.sovereignNavy,
                    icon: Icons.shield_rounded,
                  ),
                  _DashboardKpiCard(
                    label: 'PII Leaks Logged',
                    value: '${summary?.piiLeaksLogged ?? 0}',
                    accent: AppColors.safeEmerald,
                    icon: Icons.lock_outline_rounded,
                  ),
                  _DashboardKpiCard(
                    label: 'Avg Rust Latency',
                    value: summary != null
                        ? '${summary.avgRustLatencyMs.toStringAsFixed(1)} ms'
                        : '—',
                    accent: AppColors.safeEmerald,
                    icon: Icons.bolt_rounded,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // 4 Quick Action Cards
          const Text(
            'Quick Actions',
            style: TextStyle(
              color: AppColors.sovereignNavy,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          BlocBuilder<ProtectionBloc, ProtectionState>(
            builder: (context, protState) {
              final vaultCount = protState.activeVaults.length;
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.05,
                children: [
                  _QuickActionTile(
                    icon: Icons.shield_outlined,
                    title: 'Shield Text / File',
                    subtitle: 'FR/AR + PDF/DOCX',
                    color: AppColors.protectionCobalt,
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  _QuickActionTile(
                    icon: Icons.analytics_outlined,
                    title: 'Run Eval Lab',
                    subtitle: 'Recall & Utility Loss',
                    color: AppColors.sovereignNavy,
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  _QuickActionTile(
                    icon: Icons.fact_check_outlined,
                    title: 'Verify Zero-PII',
                    subtitle: 'Live Audit Search',
                    color: AppColors.safeEmerald,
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
                  ),
                  _QuickActionTile(
                    icon: Icons.memory_rounded,
                    title: 'Active Vaults ($vaultCount)',
                    subtitle: '15m RAM TTL',
                    color: AppColors.warningAmber,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: context.read<ProtectionBloc>(),
                            child: const VaultSessionPage(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // Recent Metadata-Only Activity (last 3 events)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Recent Metadata-Only Activity',
                  style: TextStyle(
                    color: AppColors.sovereignNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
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
                child: const Text('View All'),
              ),
            ],
          ),
          BlocBuilder<EvaluationBloc, EvaluationState>(
            builder: (context, evalState) {
              final recent = evalState.auditLogs.take(3).toList();
              if (recent.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'No audit metadata loaded yet.',
                      style: TextStyle(color: AppColors.slateMuted, fontSize: 12.5),
                    ),
                  ),
                );
              }
              return Column(
                children: recent.map((entry) {
                  final isBlocked = entry.action == 'blocked';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          isBlocked
                              ? Icons.block_rounded
                              : Icons.verified_user_rounded,
                          color: isBlocked
                              ? AppColors.riskCrimson
                              : AppColors.safeEmerald,
                        ),
                        title: Text(
                          '${entry.bank} • ${entry.action.toUpperCase()} (${entry.totalMasked} masked)',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sovereignNavy,
                          ),
                        ),
                        subtitle: Text(
                          '${entry.channel.toUpperCase()} • ${entry.sourceIp} • ${entry.latencyMs.toStringAsFixed(1)} ms',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.slateMuted,
                          ),
                        ),
                        trailing: const Text(
                          '0 PII',
                          style: TextStyle(
                            color: AppColors.safeEmerald,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DashboardKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  const _DashboardKpiCard({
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
                Icon(icon, size: 15, color: accent),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 11.5,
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
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.sovereignNavy,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.slateMuted,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
