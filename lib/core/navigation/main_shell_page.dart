import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/curved_bottom_nav_bar.dart';
import 'package:privagate_mobile/core/widgets/privagate_drawer.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';
import 'package:privagate_mobile/features/evaluation/presentation/pages/evaluation_lab_page.dart';
import 'package:privagate_mobile/features/governance/presentation/pages/gov_control_page.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/shield_input_page.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/vault_session_page.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';
import 'package:privagate_mobile/injection_container.dart';

/// 4-Tab Application Shell for PRIVAGATE with persistent shared [CurvedBottomNavBar],
/// modern [PrivagateDrawer], streamlined AppBar, and per-tab nested [Navigator] stacks:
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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

  void _openAuditProofFromDrawer() {
    setState(() => _currentIndex = 2);
    _navigatorKeys[2].currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<EvaluationBloc>(),
          child: const AuditLogProofPage(),
        ),
      ),
    );
  }

  void _showHowItWorksSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ctx.tr('howItWorks.title'),
                style: const TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ctx.tr('howItWorks.subtitle'),
                style:
                    const TextStyle(color: AppColors.slateMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              _StepRow(
                icon: Icons.document_scanner_rounded,
                title: ctx.tr('howItWorks.step1Title'),
                subtitle: ctx.tr('howItWorks.step1Body'),
              ),
              const SizedBox(height: 10),
              _StepRow(
                icon: Icons.hub_rounded,
                title: ctx.tr('howItWorks.step2Title'),
                subtitle: ctx.tr('howItWorks.step2Body'),
              ),
              const SizedBox(height: 10),
              _StepRow(
                icon: Icons.workspace_premium_outlined,
                title: ctx.tr('howItWorks.step3Title'),
                subtitle: ctx.tr('howItWorks.step3Body'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Streamlined AppBar: Drawer menu button + PRIVAGATE brand + compact engine status pill.
  /// Language selector, Help, and Sign Out are organized cleanly inside [PrivagateDrawer].
  PreferredSizeWidget _buildRootAppBar(BuildContext context) {
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.sovereignNavy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        tooltip: 'Open navigation menu',
        icon: const Icon(
          Icons.menu_rounded,
          color: AppColors.sovereignNavy,
          size: 24,
        ),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.slateBorder),
      ),
      titleSpacing: 0,
      title: const Row(
        children: [
          Icon(
            Icons.shield_rounded,
            size: 21,
            color: AppColors.sovereignNavy,
          ),
          SizedBox(width: 7),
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
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Center(
            child: runtimeConfig != null
                ? ListenableBuilder(
                    listenable: runtimeConfig,
                    builder: (context, _) => SourceStatusBadge(
                      source: runtimeConfig.detectedSource,
                    ),
                  )
                : const SourceStatusBadge(
                    source: DataSourceType.mockFallback,
                  ),
          ),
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
        if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
          _scaffoldKey.currentState?.closeDrawer();
          return;
        }
        final currentNav = _navigatorKeys[_currentIndex].currentState;
        if (currentNav != null && currentNav.canPop()) {
          currentNav.pop();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: PrivagateDrawer(
          user: widget.user,
          currentIndex: _currentIndex,
          onSelectTab: _onSelectTab,
          onOpenAuditProof: _openAuditProofFromDrawer,
          onShowHowItWorks: () => _showHowItWorksSheet(context),
        ),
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
        bottomNavigationBar: CurvedBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onSelectTab,
          items: [
            CurvedNavItem(
              icon: Icons.shield_outlined,
              activeIcon: Icons.shield_rounded,
              label: context.tr('nav.shield'),
            ),
            CurvedNavItem(
              icon: Icons.account_balance_wallet_outlined,
              activeIcon: Icons.account_balance_wallet_rounded,
              label: context.tr('nav.vault'),
            ),
            CurvedNavItem(
              icon: Icons.verified_user_outlined,
              activeIcon: Icons.verified_user_rounded,
              label: context.tr('nav.policy'),
            ),
            CurvedNavItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: context.tr('nav.settings'),
            ),
          ],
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
