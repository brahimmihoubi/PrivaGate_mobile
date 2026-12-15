import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/evaluation/domain/entities/audit_log_entry.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_event.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_state.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';

/// Tab 0 — PRIVAGATE Sovereign BankTech Home Overview.
///
/// Structured around 4 high-clarity zones on the 16dp grid:
/// 1. Sovereign Status Hero Card (greeting, live status, compliance, primary CTA)
/// 2. Quick Actions Strip (1-tap launch into Shield: Text | File | Scan)
/// 3. Live 2×2 KPI Bento Grid (Entities Shielded, Active Vaults, Utility, Leakage)
/// 4. Recent Sanitized Activity (max 3 Zero-PII audit events)
class HomeDashboardPage extends StatefulWidget {
  final AuthUser user;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<int> onOpenShieldMode;
  final VoidCallback onOpenAuditProof;

  const HomeDashboardPage({
    super.key,
    required this.user,
    required this.onNavigateTab,
    required this.onOpenShieldMode,
    required this.onOpenAuditProof,
  });

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  static final RegExp _whitespace = RegExp(r'\s+');
  @override
  void initState() {
    super.initState();
    final govBloc = context.read<GovernanceBloc>();
    if (govBloc.state.telemetry == null) {
      govBloc.add(const GovernanceTelemetryRequested());
    }
    final evalBloc = context.read<EvaluationBloc>();
    if (evalBloc.state.report == null) {
      evalBloc.add(const EvaluationLoadRequested());
    }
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

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'PRIVAGATE';
    return trimmed.split(_whitespace).first;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = context.l10n.isRtl;

    return RefreshIndicator(
      color: AppColors.protectionCobalt,
      onRefresh: () async {
        context
            .read<GovernanceBloc>()
            .add(const GovernanceTelemetryRequested());
        context.read<EvaluationBloc>().add(const EvaluationLoadRequested());
        context.read<EvaluationBloc>().add(const AuditLogsLoadRequested());
      },
      child: BlocBuilder<GovernanceBloc, GovernanceState>(
        // Only telemetry is rendered here; ignore toggling/info/error emissions.
        buildWhen: (prev, curr) => prev.telemetry != curr.telemetry,
        builder: (context, govState) {
          final telemetry = govState.telemetry;
          final protectionEnabled = telemetry?.protectionEnabled ?? true;
          final entitiesShielded =
              telemetry?.summary.entitiesShieldedToday ?? 1240;
          final piiLeaks = telemetry?.summary.piiLeaksLogged ?? 0;

          return BlocBuilder<ProtectionBloc, ProtectionState>(
            // Only the vault count is shown; skip protect/rehydrate emissions.
            buildWhen: (prev, curr) =>
                prev.activeVaults.length != curr.activeVaults.length,
            builder: (context, protState) {
              final activeVaults = protState.activeVaults.length;

              return BlocBuilder<EvaluationBloc, EvaluationState>(
                buildWhen: (prev, curr) =>
                    prev.report != curr.report ||
                    prev.auditLogs != curr.auditLogs,
                builder: (context, evalState) {
                  final utilityPct = evalState
                          .report?.utilityLoss.balancedProtectedPct
                          .toStringAsFixed(0) ??
                      '96';
                  final recentEvents =
                      evalState.auditLogs.take(3).toList(growable: false);

                  return ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      // 1. Sovereign Status Hero Card
                      _SovereignHeroCard(
                        greeting:
                            '${context.tr('home.welcomeBack')}, ${_firstName(widget.user.name)}',
                        institutionCode: widget.user.institutionCode,
                        protectionEnabled: protectionEnabled,
                        statusLabel: protectionEnabled
                            ? context.tr('home.statusActive')
                            : context.tr('home.statusPaused'),
                        complianceLabel: context.tr('app.compliance'),
                        ctaLabel: context.tr('home.primaryCta'),
                        onPrimaryCta: () {
                          HapticFeedback.lightImpact();
                          widget.onOpenShieldMode(1); // File mode
                        },
                      ),
                      const SizedBox(height: 20),

                      // 2. Quick Actions (3 Equal-Width Tiles: Text | File | Scan)
                      _HomeSectionTitle(
                        title: context.tr('home.quickActions'),
                        isRtl: isRtl,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.text_fields_rounded,
                              label: context.tr('shield.tabText'),
                              onTap: () => widget.onOpenShieldMode(0),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.upload_file_rounded,
                              label: context.tr('shield.tabFile'),
                              onTap: () => widget.onOpenShieldMode(1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.document_scanner_rounded,
                              label: context.tr('shield.tabScan'),
                              onTap: () => widget.onOpenShieldMode(2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 3. Live 2×2 KPI Grid
                      _HomeSectionTitle(
                        title: context.tr('home.overview'),
                        isRtl: isRtl,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _HomeKpiCard(
                              value: _formatCount(entitiesShielded),
                              label: context.tr('home.kpiShielded'),
                              icon: Icons.shield_rounded,
                              accentColor: AppColors.protectionCobalt,
                              accentSoftColor: AppColors.protectionCobaltSoft,
                              onTap: () => widget.onNavigateTab(1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HomeKpiCard(
                              value: '$activeVaults',
                              label: context.tr('home.kpiVaults'),
                              icon: Icons.account_balance_wallet_rounded,
                              accentColor: AppColors.sovereignNavy,
                              accentSoftColor: AppColors.slateSurface,
                              onTap: () => widget.onNavigateTab(2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _HomeKpiCard(
                              value: '$utilityPct%',
                              label: context.tr('home.kpiUtility'),
                              icon: Icons.analytics_outlined,
                              accentColor: AppColors.sovereignNavyLight,
                              accentSoftColor: AppColors.slateSurface,
                              onTap: () => widget.onNavigateTab(3),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HomeKpiCard(
                              value: piiLeaks == 0 ? '0%' : '$piiLeaks',
                              label: context.tr('home.kpiLeakage'),
                              icon: Icons.verified_user_rounded,
                              accentColor: piiLeaks == 0
                                  ? AppColors.safeEmerald
                                  : AppColors.riskCrimson,
                              accentSoftColor: piiLeaks == 0
                                  ? AppColors.safeEmeraldSoft
                                  : AppColors.riskCrimsonSoft,
                              onTap: widget.onOpenAuditProof,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 4. Recent Protection Activity (Max 3 Sanitized Events)
                      _HomeSectionTitle(
                        title: context.tr('home.recentActivity'),
                        isRtl: isRtl,
                        trailing: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.protectionCobalt,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            widget.onOpenAuditProof();
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.tr('home.viewAll'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                isRtl
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                size: 17,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      PrivagateSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: recentEvents.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  context.tr('home.emptyActivity'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : Column(
                                children: List.generate(recentEvents.length,
                                    (index) {
                                  final entry = recentEvents[index];
                                  return Column(
                                    children: [
                                      _RecentActivityRow(
                                        entry: entry,
                                        piiUnit:
                                            context.tr('home.piiMaskedUnit'),
                                        onTap: widget.onOpenAuditProof,
                                      ),
                                      if (index < recentEvents.length - 1)
                                        const Divider(
                                          height: 1,
                                          indent: 62,
                                          endIndent: 14,
                                          color: AppColors.slateBorder,
                                        ),
                                    ],
                                  );
                                }),
                              ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _SovereignHeroCard extends StatelessWidget {
  final String greeting;
  final String institutionCode;
  final bool protectionEnabled;
  final String statusLabel;
  final String complianceLabel;
  final String ctaLabel;
  final VoidCallback onPrimaryCta;

  const _SovereignHeroCard({
    required this.greeting,
    required this.institutionCode,
    required this.protectionEnabled,
    required this.statusLabel,
    required this.complianceLabel,
    required this.ctaLabel,
    required this.onPrimaryCta,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        protectionEnabled ? AppColors.safeEmerald : AppColors.riskCrimson;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.sovereignNavy,
            AppColors.sovereignNavyLight,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.sovereignNavy.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  institutionCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '$statusLabel • $complianceLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: protectionEnabled
                                ? AppColors.safeEmeraldSoft
                                : AppColors.riskCrimsonSoft,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.protectionCobalt,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onPrimaryCta,
            icon: const Icon(Icons.shield_rounded, size: 19),
            label: Text(
              ctaLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSectionTitle extends StatelessWidget {
  final String title;
  final bool isRtl;
  final Widget? trailing;

  const _HomeSectionTitle({
    required this.title,
    required this.isRtl,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.slateMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: isRtl ? 0 : 0.7,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.protectionCobaltSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppColors.protectionCobalt,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                color: AppColors.sovereignNavy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeKpiCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color accentColor;
  final Color accentSoftColor;
  final VoidCallback onTap;

  const _HomeKpiCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.accentSoftColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PrivagateSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentSoftColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.slateMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivityRow extends StatelessWidget {
  final AuditLogEntry entry;
  final String piiUnit;
  final VoidCallback onTap;

  const _RecentActivityRow({
    required this.entry,
    required this.piiUnit,
    required this.onTap,
  });

  IconData _iconForChannel(String channel) {
    final lower = channel.toLowerCase();
    if (lower.contains('scan') || lower.contains('ocr')) {
      return Icons.document_scanner_outlined;
    }
    if (lower.contains('file') || lower.contains('pdf') || lower.contains('doc')) {
      return Icons.description_outlined;
    }
    return Icons.shield_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.slateSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Icon(
                _iconForChannel(entry.channel),
                size: 18,
                color: AppColors.sovereignNavy,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.bank} • ${entry.channel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.mode.toUpperCase()} • ${entry.latencyMs.toStringAsFixed(1)} ms',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.safeEmeraldSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${entry.totalMasked} $piiUnit',
                style: const TextStyle(
                  color: AppColors.safeEmerald,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
