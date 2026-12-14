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
import 'package:himayagate_mobile/features/protection/presentation/pages/shield_input_page.dart';
import 'package:himayagate_mobile/features/protection/presentation/pages/vault_session_page.dart';
import 'package:himayagate_mobile/injection_container.dart';

/// 4-Tab Application Shell for PRIVAGATE with persistent shared [CurvedBottomNavBar]
/// and per-tab nested [Navigator] stacks:
/// 1. Shield   -> `ShieldInputPage` [Text | File | Scan] -> `ShieldResultPage` -> `DiffInspectorPage`
/// 2. Vault    -> `VaultSessionPage` (Ephemeral Vault TTL, Rehydrate & Purge)
/// 3. Policy   -> `EvaluationLabPage` (Policy & Audit) -> `AuditLogProofPage`
/// 4. Settings -> `GovControlPage` (Gateway Controls & Runtime Connectivity)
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

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onSelectTab(int index) {
    if (index == _currentIndex) {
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
                'How PRIVAGATE Works',
                style: TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Protect Before You Share — Compliant with Algerian Law 18-07 & Law 25-11.',
                style: TextStyle(color: AppColors.slateMuted, fontSize: 12.5),
              ),
              SizedBox(height: 16),
              _StepRow(
                icon: Icons.document_scanner_rounded,
                title: '1. Multi-Layer Detection (Regex + NER + OCR + OpenCV)',
                subtitle:
                    'Detects names, addresses, Algerian phones, RIB/RIP, CCP, NIF, NIN, and cards across text, PDF, DOCX, and camera scans.',
              ),
              SizedBox(height: 10),
              _StepRow(
                icon: Icons.hub_rounded,
                title: '2. Consistent Pseudonymization (3 Protection Levels)',
                subtitle:
                    'Choose Personal, Financial, or Strict protection while preserving operational utility for AI analysis.',
              ),
              SizedBox(height: 10),
              _StepRow(
                icon: Icons.workspace_premium_outlined,
                title: '3. Ephemeral Vault & Digital Certificate',
                subtitle:
                    'In-memory RAM mappings auto-purge in 15m with SHA-256 verification and zero raw PII in logs.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildRootAppBar(BuildContext context) {
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.sovereignNavy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.slateBorder),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.shield_rounded,
            size: 22,
            color: AppColors.sovereignNavy,
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'PRIVAGATE',
              style: TextStyle(
                color: AppColors.sovereignNavy,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        if (runtimeConfig != null)
          ListenableBuilder(
            listenable: runtimeConfig,
            builder: (context, _) => _LanguageSwitcher(
              activeCode: runtimeConfig.languageCode,
              onSelected: runtimeConfig.updateLanguage,
            ),
          ),
        IconButton(
          tooltip: 'How PRIVAGATE Works',
          icon: const Icon(
            Icons.help_outline_rounded,
            size: 20,
            color: AppColors.slateMuted,
          ),
          onPressed: () => _showHowItWorksSheet(context),
        ),
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(
            Icons.logout_rounded,
            size: 19,
            color: AppColors.slateMuted,
          ),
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
            appBar: _buildRootAppBar(context),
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
              rootBody: ShieldInputPage(
                user: widget.user,
                showAppBar: false,
              ),
            ),
            _buildTabNavigator(
              tabIndex: 1,
              rootBody: const VaultSessionPage(showAppBar: false),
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
        bottomNavigationBar: CurvedBottomNavBar.privagate(
          currentIndex: _currentIndex,
          onTap: _onSelectTab,
        ),
      ),
    );
  }
}

/// Compact `EN | FR | عربي` language toggle matching Screen 1.
class _LanguageSwitcher extends StatelessWidget {
  final String activeCode;
  final ValueChanged<String> onSelected;

  const _LanguageSwitcher({
    required this.activeCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const items = [('EN', 'EN'), ('FR', 'FR'), ('AR', 'عربي')];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                '|',
                style: TextStyle(color: AppColors.slateBorder, fontSize: 11),
              ),
            ),
          InkWell(
            onTap: () => onSelected(items[i].$1),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                items[i].$2,
                style: TextStyle(
                  color: activeCode == items[i].$1
                      ? AppColors.sovereignNavy
                      : AppColors.slateMuted,
                  fontSize: 11.5,
                  fontWeight: activeCode == items[i].$1
                      ? FontWeight.w800
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ],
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
