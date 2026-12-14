import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_event.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_state.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Screen 8 — Zero-Leakage Audit Logs & Interactive "Verify Zero PII" Search.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('audit.title')),
        actions: [
          BlocBuilder<EvaluationBloc, EvaluationState>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: SourceStatusBadge(source: state.logsSource)),
            ),
          ),
        ],
      ),
      body: BlocBuilder<EvaluationBloc, EvaluationState>(
        builder: (context, state) {
          final hasQuery = state.piiSearchQuery.isNotEmpty;
          final zeroMatches = hasQuery && state.piiSearchMatches == 0;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Interactive "Verify Zero PII in Logs" Search Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr('audit.verifyTitle'),
                          style: const TextStyle(
                            color: AppColors.sovereignNavy,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr('audit.verifySubtitle'),
                          style: const TextStyle(
                            color: AppColors.slateMuted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchController,
                          onChanged: (val) => context
                              .read<EvaluationBloc>()
                              .add(ZeroPiiSearchChanged(val)),
                          decoration: InputDecoration(
                            hintText: context.tr('audit.searchHint'),
                            prefixIcon: const Icon(Icons.search_rounded),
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
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ActionChip(
                              label: const Text('كريم بن علي'),
                              onPressed: () {
                                _searchController.text = 'كريم بن علي';
                                context
                                    .read<EvaluationBloc>()
                                    .add(const ZeroPiiSearchChanged('كريم بن علي'));
                              },
                            ),
                            ActionChip(
                              label: const Text('00799999'),
                              onPressed: () {
                                _searchController.text = '00799999';
                                context
                                    .read<EvaluationBloc>()
                                    .add(const ZeroPiiSearchChanged('00799999'));
                              },
                            ),
                          ],
                        ),
                        if (hasQuery) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: zeroMatches
                                  ? AppColors.safeEmeraldSoft
                                  : AppColors.warningAmberSoft,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: (zeroMatches
                                        ? AppColors.safeEmerald
                                        : AppColors.warningAmber)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  zeroMatches
                                      ? Icons.verified_user_rounded
                                      : Icons.info_outline_rounded,
                                  color: zeroMatches
                                      ? AppColors.safeEmerald
                                      : AppColors.warningAmber,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    zeroMatches
                                        ? context.tr('audit.zeroMatchesConfirmed')
                                        : '${state.piiSearchMatches} metadata match(es) found (non-PII fields such as bank code or IP).',
                                    style: TextStyle(
                                      color: zeroMatches
                                          ? AppColors.safeEmerald
                                          : AppColors.warningAmber,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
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
                const SizedBox(height: 16),

                // Sanitized Metadata-Only Audit Feed
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('audit.sanitizedEvents'),
                        style: const TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh logs',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      onPressed: () => context
                          .read<EvaluationBloc>()
                          .add(const AuditLogsLoadRequested()),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (state.isLoadingLogs && state.auditLogs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ...state.auditLogs.map((entry) {
                    final isBlocked = entry.action == 'blocked';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isBlocked
                                          ? AppColors.riskCrimsonSoft
                                          : AppColors.safeEmeraldSoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      entry.action.toUpperCase(),
                                      style: TextStyle(
                                        color: isBlocked
                                            ? AppColors.riskCrimson
                                            : AppColors.safeEmerald,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${entry.bank} • ${entry.channel.toUpperCase()}',
                                    style: const TextStyle(
                                      color: AppColors.sovereignNavy,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${entry.latencyMs.toStringAsFixed(1)} ms',
                                    style: const TextStyle(
                                      color: AppColors.slateMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'UUID: ${entry.requestUuid} • IP DZ: ${entry.sourceIp}',
                                style: const TextStyle(
                                  color: AppColors.slateMuted,
                                  fontSize: 11.5,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.counts.isEmpty
                                          ? 'Entities: none (request blocked)'
                                          : 'Counts: ${entry.counts.entries.map((e) => '${e.key}:${e.value}').join(', ')}',
                                      style: const TextStyle(
                                        color: AppColors.slateInk,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.safeEmeraldSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'raw_pii_stored: ${entry.rawPiiStored}',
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
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
