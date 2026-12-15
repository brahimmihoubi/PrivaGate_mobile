import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/security/screen_protection_service.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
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
  /// Shared 1 Hz clock. Only the TTL texts listen to it, so the page itself
  /// never rebuilds on each tick.
  final ValueNotifier<DateTime> _clock = ValueNotifier<DateTime>(DateTime.now());
  Timer? _ticker;
  bool _tickerModeEnabled = true;
  bool _hasSessions = false;

  @override
  void initState() {
    super.initState();
    _hasSessions =
        context.read<ProtectionBloc>().state.activeVaults.isNotEmpty;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `IndexedStack` disables TickerMode for hidden tabs, so the countdown
    // pauses automatically while the user is on another tab.
    _tickerModeEnabled = TickerMode.of(context);
    _syncTicker();
  }

  /// Runs the 1 Hz ticker only when the tab is visible AND sessions exist.
  void _syncTicker() {
    final shouldTick = _tickerModeEnabled && _hasSessions;
    if (shouldTick && _ticker == null) {
      _clock.value = DateTime.now();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        _clock.value = DateTime.now();
      });
    } else if (!shouldTick && _ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _clock.dispose();
    super.dispose();
  }

  static String _formatDuration(Duration d) {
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
      unawaited(HapticFeedback.lightImpact());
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
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProtectionBloc, ProtectionState>(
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
          ),
          BlocListener<ProtectionBloc, ProtectionState>(
            listenWhen: (prev, curr) =>
                prev.activeVaults.isEmpty != curr.activeVaults.isEmpty,
            listener: (context, state) {
              _hasSessions = state.activeVaults.isNotEmpty;
              _syncTicker();
            },
          ),
        ],
        child: BlocBuilder<ProtectionBloc, ProtectionState>(
        buildWhen: (prev, curr) =>
            prev.activeVaults != curr.activeVaults ||
            prev.isVaultBusy != curr.isVaultBusy,
        builder: (context, state) {
          final sessions = state.activeVaults;

          return SafeArea(
            top: widget.showAppBar,
            bottom: widget.showAppBar,
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        context.tr('vault.title'),
                        style: AppTypography.screenTitle,
                      ),
                      Flexible(
                        child: ValueListenableBuilder<DateTime>(
                          valueListenable: _clock,
                          builder: (context, now, _) {
                            final maxRemaining = sessions.isEmpty
                                ? Duration.zero
                                : sessions
                                    .map((s) => s.remainingAt(now))
                                    .reduce((a, b) => a > b ? a : b);
                            return Text(
                              '${sessions.length} ${context.tr('vault.activeSessions')} • ${_formatDuration(maxRemaining)}',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.tabularMeta,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Ephemeral Vault Info Card (Screen 3)
                  PrivagateTrustBanner(
                    tone: PrivagateBannerTone.info,
                    icon: Icons.lock_outline_rounded,
                    title: context.tr('vault.bannerTitle'),
                    subtitle: context.tr('vault.bannerSubtitle'),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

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
                                Text(
                                  context.tr('vault.emptyTitle'),
                                  style: const TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.tr('vault.emptySubtitle'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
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
                                clock: _clock,
                                formatDuration: _formatDuration,
                                isBusy: state.isVaultBusy,
                                onRehydrate: () async {
                                  unawaited(HapticFeedback.lightImpact());
                                  await ScreenProtectionService
                                      .pushSensitiveScope();
                                  try {
                                    if (!context.mounted) return;
                                    await showModalBottomSheet<void>(
                                      context: context,
                                      showDragHandle: true,
                                      backgroundColor: Colors.white,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20),
                                        ),
                                      ),
                                      builder: (ctx) => SafeArea(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            20,
                                            4,
                                            20,
                                            24,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                'RAM Rehydration Verified',
                                                style: AppTypography.cardTitle
                                                    .copyWith(fontSize: 16),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '${session.documentName} • ${session.entityCount} tokens restored in RAM (screenshots blocked).',
                                                style: AppTypography.caption,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  } finally {
                                    await ScreenProtectionService
                                        .popSensitiveScope();
                                  }
                                },
                                onPurge: () {
                                  unawaited(HapticFeedback.lightImpact());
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
      ),
    );
  }
}

class _VaultSessionCard extends StatelessWidget {
  final VaultSession session;
  final ValueListenable<DateTime> clock;
  final String Function(Duration) formatDuration;
  final bool isBusy;
  final VoidCallback onRehydrate;
  final VoidCallback onPurge;

  const _VaultSessionCard({
    required this.session,
    required this.clock,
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
    return PrivagateSurfaceCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.protectionCobaltSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    _iconForFile(session.documentName),
                    color: AppColors.protectionCobalt,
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
                        style: AppTypography.cardTitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${session.entityCount} ${context.tr('vault.maskedTokens')}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Only this TTL column rebuilds on each clock tick.
                ValueListenableBuilder<DateTime>(
                  valueListenable: clock,
                  builder: (context, now, _) {
                    final remaining = session.remainingAt(now);
                    final isLowTtl = remaining.inMinutes < 3;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          context.tr('vault.ttl'),
                          style: AppTypography.sectionOverline.copyWith(
                            color: isLowTtl
                                ? AppColors.warningAmber
                                : AppColors.sovereignNavy,
                          ),
                        ),
                        Text(
                          '${formatDuration(remaining)} ${context.tr('vault.left')}',
                          style: AppTypography.tabularMeta.copyWith(
                            color: isLowTtl
                                ? AppColors.warningAmber
                                : AppColors.slateMuted,
                          ),
                        ),
                      ],
                    );
                  },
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
    );
  }
}
