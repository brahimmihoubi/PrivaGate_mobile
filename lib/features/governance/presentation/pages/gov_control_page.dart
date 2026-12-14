import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/network/dio_client.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_event.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_state.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/vault_session_page.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Screen 9 — National Oversight Controls, Institutions CRUD, & Runtime Demo Settings (Tab 4).
class GovControlPage extends StatefulWidget {
  const GovControlPage({super.key});

  @override
  State<GovControlPage> createState() => _GovControlPageState();
}

class _GovControlPageState extends State<GovControlPage> {
  late final TextEditingController _baseUrlController;
  bool _testingHealth = false;

  @override
  void initState() {
    super.initState();
    final config = sl<RuntimeConfig>();
    _baseUrlController = TextEditingController(text: config.baseUrl);
    final bloc = context.read<GovernanceBloc>();
    if (bloc.state.telemetry == null) {
      bloc.add(const GovernanceTelemetryRequested());
    }
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    super.dispose();
  }

  Future<void> _confirmGlobalSwitch(BuildContext context, bool nextValue) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          nextValue
              ? 'Enable National Protection Gateway?'
              : 'Disable National Protection Gateway?',
        ),
        content: Text(
          nextValue
              ? 'All active Algerian banks will resume real-time PII pseudonymization.'
              : 'WARNING: Turning OFF the global kill-switch suspends protection across connected institutions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: nextValue
                  ? AppColors.safeEmerald
                  : AppColors.riskCrimson,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(nextValue ? 'Turn ON' : 'Turn OFF'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      HapticFeedback.lightImpact();
      context.read<GovernanceBloc>().add(GovernanceGatewayToggled(nextValue));
    }
  }

  Future<void> _testConnection() async {
    setState(() => _testingHealth = true);
    final config = sl<RuntimeConfig>();
    await config.updateBaseUrl(_baseUrlController.text);
    final isLive = await sl<DioClient>().probeHealth();
    if (!mounted) return;
    setState(() => _testingHealth = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isLive
              ? 'Connected to Live Gateway (${config.baseUrl})'
              : config.lastHealthMessage ??
                  'Gateway unreachable — Hybrid Mock Fallback active',
        ),
        backgroundColor:
            isLive ? AppColors.safeEmerald : AppColors.warningAmber,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final runtimeConfig = sl<RuntimeConfig>();

    return BlocConsumer<GovernanceBloc, GovernanceState>(
      listenWhen: (prev, curr) =>
          (prev.infoMessage != curr.infoMessage && curr.infoMessage != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.infoMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.infoMessage!),
              backgroundColor: AppColors.safeEmerald,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.riskCrimson,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final telemetry = state.telemetry;
        final enabled = telemetry?.protectionEnabled ?? true;
        final institutions = telemetry?.institutions ?? const [];

        return RefreshIndicator(
          onRefresh: () async {
            context
                .read<GovernanceBloc>()
                .add(const GovernanceTelemetryRequested());
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Master Global Protection Kill-Switch
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: enabled
                              ? AppColors.safeEmeraldSoft
                              : AppColors.riskCrimsonSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          enabled
                              ? Icons.power_settings_new_rounded
                              : Icons.gpp_bad_rounded,
                          color: enabled
                              ? AppColors.safeEmerald
                              : AppColors.riskCrimson,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('settings.globalGateway'),
                              style: const TextStyle(
                                color: AppColors.sovereignNavy,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              enabled
                                  ? context.tr('settings.gatewayOn')
                                  : context.tr('settings.gatewayOff'),
                              style: TextStyle(
                                color: enabled
                                    ? AppColors.safeEmerald
                                    : AppColors.riskCrimson,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: enabled,
                        activeColor: AppColors.safeEmerald,
                        onChanged: state.isUpdating
                            ? null
                            : (val) => _confirmGlobalSwitch(context, val),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Connected Algerian Institutions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.tr('settings.connectedInstitutions').toUpperCase(),
                      style: AppTypography.sectionOverline,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (telemetry != null)
                    SourceStatusBadge(source: telemetry.source),
                ],
              ),
              const SizedBox(height: 8),
              if (state.isLoading && institutions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ...institutions.map((inst) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        inst.name,
                                        style: const TextStyle(
                                          color: AppColors.sovereignNavy,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${inst.code} • IP DZ: ${inst.ipRange} • Mode: ${inst.defaultMode}',
                                        style: const TextStyle(
                                          color: AppColors.slateMuted,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: inst.isActive,
                                  activeColor: AppColors.safeEmerald,
                                  onChanged: state.isUpdating
                                      ? null
                                      : (active) {
                                          context.read<GovernanceBloc>().add(
                                                GovernanceInstitutionStatusChanged(
                                                  institutionId: inst.id,
                                                  status: active
                                                      ? 'active'
                                                      : 'suspended',
                                                ),
                                              );
                                        },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Daily Quota: ${inst.reqToday} / ${inst.dailyQuota} req',
                                    style: const TextStyle(
                                      color: AppColors.slateMuted,
                                      fontSize: 11.5,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  inst.status.toUpperCase(),
                                  style: TextStyle(
                                    color: inst.isActive
                                        ? AppColors.safeEmerald
                                        : AppColors.riskCrimson,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: inst.quotaUsage,
                                minHeight: 6,
                                backgroundColor: AppColors.slateBorder,
                                color: inst.isActive
                                    ? AppColors.protectionCobalt
                                    : AppColors.slateMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 14),

              // Demo & Connectivity Settings Card (Runtime BASE_URL & API_MODE)
              ListenableBuilder(
                listenable: runtimeConfig,
                builder: (context, _) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            context.tr('settings.demoConnectivity'),
                            style: const TextStyle(
                              color: AppColors.sovereignNavy,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr('settings.demoConnectivityDesc'),
                            style: const TextStyle(
                              color: AppColors.slateMuted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<ApiMode>(
                            segments: const [
                              ButtonSegment(
                                value: ApiMode.hybrid,
                                label: Text('Hybrid'),
                              ),
                              ButtonSegment(
                                value: ApiMode.live,
                                label: Text('Live'),
                              ),
                              ButtonSegment(
                                value: ApiMode.mock,
                                label: Text('Mock'),
                              ),
                            ],
                            selected: {runtimeConfig.apiMode},
                            onSelectionChanged: (sel) {
                              runtimeConfig.updateApiMode(sel.first);
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _baseUrlController,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: context.tr('settings.baseUrlLabel'),
                              hintText: 'http://10.0.2.2:8000/api/v1',
                              prefixIcon: const Icon(Icons.dns_outlined),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.sovereignNavy,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _testingHealth ? null : _testConnection,
                            icon: _testingHealth
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.wifi_tethering_rounded,
                                    size: 18),
                            label: Text(
                              _testingHealth
                                  ? context.tr('settings.probingHealth')
                                  : context.tr('settings.saveAndTest'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Link to Screen 10: Active Ephemeral RAM Vaults
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ProtectionBloc>(),
                        child: const VaultSessionPage(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.memory_rounded, size: 18),
                label: Text(context.tr('settings.manageVaults')),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
