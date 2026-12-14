import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/vault_session.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';

/// Screen 10 — Active Ephemeral RAM Vaults & Live TTL Countdown.
class VaultSessionPage extends StatefulWidget {
  const VaultSessionPage({super.key});

  @override
  State<VaultSessionPage> createState() => _VaultSessionPageState();
}

class _VaultSessionPageState extends State<VaultSessionPage> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _confirmEmergencyPurgeAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Emergency Purge All Vaults?'),
        content: const Text(
          'This immediately destroys all ephemeral RAM vault mappings for this session. Local rehydration will no longer be possible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.riskCrimson,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Purge All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      HapticFeedback.lightImpact();
      context
          .read<ProtectionBloc>()
          .add(const ProtectionPurgeAllVaultsRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ephemeral RAM Vaults'),
      ),
      body: BlocConsumer<ProtectionBloc, ProtectionState>(
        listenWhen: (prev, curr) =>
            prev.infoBanner != curr.infoBanner && curr.infoBanner != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.infoBanner!),
              backgroundColor: AppColors.safeEmerald,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        builder: (context, state) {
          final sessions = state.activeVaults;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.sovereignNavy,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.memory_rounded,
                          color: AppColors.safeEmerald,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Isolated DashMap RAM Vaults (15m TTL) — metadata only is shown here; zero raw PII is stored on device.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: sessions.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 52,
                                  color: AppColors.slateMuted
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No Active Ephemeral Vaults',
                                  style: TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Shield a document to create a 15-minute RAM vault session.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: sessions.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final session = sessions[index];
                              return _VaultSessionCard(
                                session: session,
                                now: _now,
                                formatDuration: _formatDuration,
                                isBusy: state.isVaultBusy,
                                onPurge: () {
                                  HapticFeedback.lightImpact();
                                  context.read<ProtectionBloc>().add(
                                        ProtectionPurgeSpecificVaultRequested(
                                          session.vaultToken,
                                        ),
                                      );
                                },
                              );
                            },
                          ),
                  ),
                  if (sessions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.riskCrimson,
                      ),
                      onPressed: state.isVaultBusy
                          ? null
                          : () => _confirmEmergencyPurgeAll(context),
                      icon: const Icon(Icons.delete_forever_rounded, size: 20),
                      label: Text(
                        'Emergency Purge All Vaults (${sessions.length})',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VaultSessionCard extends StatelessWidget {
  final VaultSession session;
  final DateTime now;
  final String Function(Duration) formatDuration;
  final bool isBusy;
  final VoidCallback onPurge;

  const _VaultSessionCard({
    required this.session,
    required this.now,
    required this.formatDuration,
    required this.isBusy,
    required this.onPurge,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = session.remainingAt(now);
    final progress = session.progressAt(now);
    final isLow = remaining.inMinutes < 3;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    backgroundColor: AppColors.slateBorder,
                    color: isLow
                        ? AppColors.riskCrimson
                        : AppColors.protectionCobalt,
                  ),
                  Text(
                    formatDuration(remaining),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.sovereignNavy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        session.tokenPreview,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppColors.sovereignNavy,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SourceStatusBadge(source: session.source),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.entityCount} entities • ${session.mode.label} • ${formatDuration(remaining)} remaining',
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Purge vault',
              onPressed: isBusy ? null : onPurge,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.riskCrimson,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
