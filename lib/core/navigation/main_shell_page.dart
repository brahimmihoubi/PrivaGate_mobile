import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/config/runtime_config.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/core/widgets/curved_bottom_nav_bar.dart';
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

/// 4-Tab Application Shell with persistent [CurvedBottomNavBar] and per-tab
/// nested [Navigator] stacks:
/// 1. Overview   -> `HomeDashboardPage`
/// 2. Shield     -> `ShieldInputPage -> ShieldResultPage -> DiffInspectorPage`
/// 3. Eval Lab   -> `EvaluationLabPage -> AuditLogProofPage`
/// 4. Governance -> `GovControlPage -> VaultSessionPage`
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

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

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

  void _onSelectTab(int index) {
    if (index == _currentIndex) {
      // Re-tapping the active tab pops back to that tab's root screen.
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _currentIndex = index);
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

  PreferredSizeWidget _buildRootAppBar(BuildContext context, int tabIndex) {
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return AppBar(
      title: Row(
        children: [
          const Icon(Icons.verified_user_rounded, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _titles[tabIndex],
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
    );
  }

  Widget _buildTabNavigator({
    required int tabIndex,
    required Widget rootBody,
  }) {
    return Navigator(
      key: _navigatorKeys[tabIndex],
      onGenerateRoute: (settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (navContext) => Scaffold(
            appBar: _buildRootAppBar(context, tabIndex),
            body: rootBody,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final currentNav = _navigatorKeys[_currentIndex].currentState;
        if (currentNav != null && currentNav.canPop()) {
          currentNav.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildTabNavigator(
              tabIndex: 0,
              rootBody: HomeDashboardPage(
                user: widget.user,
                onNavigateTab: _onSelectTab,
              ),
            ),
            _buildTabNavigator(
              tabIndex: 1,
              rootBody: ShieldInputPage(
                user: widget.user,
                showAppBar: false,
              ),
            ),
            _buildTabNavigator(
              tabIndex: 2,
              rootBody: const EvaluationLabPage(),
            ),
            _buildTabNavigator(
              tabIndex: 3,
              rootBody: const GovControlPage(),
            ),
          ],
        ),
        bottomNavigationBar: CurvedBottomNavBar.himayaGate(
          currentIndex: _currentIndex,
          onTap: _onSelectTab,
        ),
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
