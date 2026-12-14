import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/config/runtime_config.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:himayagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:himayagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:himayagate_mobile/features/evaluation/presentation/pages/evaluation_lab_page.dart';
import 'package:himayagate_mobile/features/governance/presentation/pages/gov_control_page.dart';
import 'package:himayagate_mobile/features/governance/presentation/pages/home_dashboard_page.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:himayagate_mobile/features/protection/presentation/pages/shield_input_page.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';
import 'package:himayagate_mobile/injection_container.dart';

/// 4-Tab Material 3 Navigation Shell (Overview · Shield · Eval Lab · Governance).
class MainShellPage extends StatefulWidget {
  final AuthUser user;
  final int initialIndex;

  const MainShellPage({
    super.key,
    required this.user,
    this.initialIndex = 0,
  });

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late int _currentIndex;

  static const _titles = [
    'HimayaGate',
    'Shield Workspace',
    'Evaluation Lab',
    'Gov Oversight',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _showHowItWorksSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'How HimayaGate Works',
                style: TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Sovereign Data Protection & Pseudonymization ("غربال ذكي") before AI use — Law 18-07 (ANPDP) compliant.',
                style: TextStyle(color: AppColors.slateMuted, fontSize: 12.5),
              ),
              SizedBox(height: 16),
              _StepRow(
                icon: Icons.document_scanner_rounded,
                title: '1. Detect Algerian Banking PII (FR & AR)',
                subtitle:
                    'Validates RIB/RIP (Mod-97), Card (Luhn), CCP, NIF, NIN, Phone DZ, DOB, and FR/AR names.',
              ),
              SizedBox(height: 10),
              _StepRow(
                icon: Icons.hub_rounded,
                title: '2. Canonical Pseudonymization & Utility',
                subtitle:
                    'Repeated IDs share [RIB_1] / [PERSON_1] while Balanced mode preserves DZD amounts & dates.',
              ),
              SizedBox(height: 10),
              _StepRow(
                icon: Icons.memory_rounded,
                title: '3. Ephemeral RAM Vault & Zero-PII Logs',
                subtitle:
                    'Mappings live only in Rust RAM (15m TTL) with instant purge. Zero raw PII ever hits SQL or logs.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final runtimeConfig = sl.isRegistered<RuntimeConfig>()
        ? sl<RuntimeConfig>()
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.verified_user_rounded, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _titles[_currentIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (runtimeConfig != null)
            ListenableBuilder(
              listenable: runtimeConfig,
              builder: (context, _) => Center(
                child: SourceStatusBadge(source: runtimeConfig.detectedSource),
              ),
            )
          else
            const Center(
              child: SourceStatusBadge(source: DataSourceType.mockFallback),
            ),
          IconButton(
            tooltip: 'How HimayaGate Works',
            icon: const Icon(Icons.help_outline_rounded, size: 21),
            onPressed: () => _showHowItWorksSheet(context),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded, size: 20),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeDashboardPage(
            user: widget.user,
            onNavigateTab: (idx) => setState(() => _currentIndex = idx),
          ),
          ShieldInputPage(
            user: widget.user,
            showAppBar: false,
          ),
          const EvaluationLabPage(),
          const GovControlPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.protectionCobaltSoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(
              Icons.dashboard_rounded,
              color: AppColors.protectionCobalt,
            ),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(
              Icons.shield_rounded,
              color: AppColors.protectionCobalt,
            ),
            label: 'Shield',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(
              Icons.analytics_rounded,
              color: AppColors.protectionCobalt,
            ),
            label: 'Eval Lab',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(
              Icons.admin_panel_settings_rounded,
              color: AppColors.protectionCobalt,
            ),
            label: 'Governance',
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _StepRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.protectionCobaltSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.protectionCobalt),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.slateMuted,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
