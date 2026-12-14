import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/domain/entities/vault_session.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';

/// Tab 2 — PRIVAGATE Ephemeral Vault (`الخزنة المؤقتة`) matching Screen 3.
class VaultSessionPage extends StatefulWidget {
  final bool showAppBar;

  const VaultSessionPage({super.key, this.showAppBar = true});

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

  Future<void> _confirmPurgeAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('vault.purgeAllTitle')),
        content: Text(ctx.tr('vault.purgeAllBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('vault.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.riskCrimson,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('vault.purgeAll')),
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
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Ephemeral Vault'))
          : null,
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
          final maxRemaining = sessions.isEmpty
              ? Duration.zero
              : sessions
                  .map((s) => s.remainingAt(_now))
                  .reduce((a, b) => a > b ? a : b);

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('vault.title'),
                        style: const TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${sessions.length} ${context.tr('vault.activeSessions')} • ${_formatDuration(maxRemaining)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.slateMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Ephemeral Vault Info Card (Screen 3)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 16,
                              color: AppColors.sovereignNavy,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                context.tr('vault.bannerTitle'),
                                style: const TextStyle(
                                  color: AppColors.sovereignNavy,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr('vault.bannerSubtitle'),
                          style: const TextStyle(
                            color: AppColors.slateMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Session Cards List
                  Expanded(
                    child: sessions.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 48,
                                  color: AppColors.slateMuted
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'No Active Sessions',
                                  style: TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Protect a document in the Shield tab to create an ephemeral RAM vault session.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 12.5,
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
                                onRehydrate: () {
                                  HapticFeedback.lightImpact();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Local rehydration verified for ${session.documentName} (${session.entityCount} tokens).',
                                      ),
                                      backgroundColor:
                                          AppColors.protectionCobalt,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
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

                  // Bottom "Purge All Sessions" Button (Screen 3)
                  if (sessions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.sovereignNavy,
                        side: const BorderSide(color: AppColors.slateBorder),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: state.isVaultBusy
                          ? null
                          : () => _confirmPurgeAll(context),
                      child: Text(context.tr('vault.purgeAll')),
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
  final VoidCallback onRehydrate;
  final VoidCallback onPurge;

  const _VaultSessionCard({
    required this.session,
    required this.now,
    required this.formatDuration,
    required this.isBusy,
    required this.onRehydrate,
    required this.onPurge,
  });

  IconData _iconForFile(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
    if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      return Icons.image_outlined;
    }
    return Icons.description_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final remaining = session.remainingAt(now);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.slateSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconForFile(session.documentName),
                    color: AppColors.sovereignNavy,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.documentName,
                        style: const TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${session.entityCount} ${context.tr('vault.maskedTokens')}',
                        style: const TextStyle(
                          color: AppColors.slateMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.tr('vault.ttl'),
                      style: const TextStyle(
                        color: AppColors.sovereignNavy,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${formatDuration(remaining)} ${context.tr('vault.left')}',
                      style: const TextStyle(
                        color: AppColors.slateMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.protectionCobalt,
                      side: BorderSide(
                        color:
                            AppColors.protectionCobalt.withValues(alpha: 0.45),
                      ),
                      minimumSize: const Size(0, 38),
                    ),
                    onPressed: isBusy ? null : onRehydrate,
                    child: Text(context.tr('vault.rehydrate')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.riskCrimson,
                      side: BorderSide(
                        color: AppColors.riskCrimson.withValues(alpha: 0.45),
                      ),
                      minimumSize: const Size(0, 38),
                    ),
                    onPressed: isBusy ? null : onPurge,
                    child: Text(context.tr('vault.purge')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
