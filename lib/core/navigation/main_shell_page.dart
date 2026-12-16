import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/curved_bottom_nav_bar.dart';
import 'package:privagate_mobile/core/widgets/privagate_app_bar.dart';
import 'package:privagate_mobile/core/widgets/privagate_drawer.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/evaluation/presentation/pages/audit_log_proof_page.dart';
import 'package:privagate_mobile/features/evaluation/presentation/pages/evaluation_lab_page.dart';
import 'package:privagate_mobile/features/governance/presentation/pages/gov_control_page.dart';
import 'package:privagate_mobile/features/governance/presentation/pages/home_dashboard_page.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/shield_input_page.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/vault_session_page.dart';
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

  /// Opens the shared [PrivagateDrawer] from any nested route inside [MainShellPage].
  static void openDrawer(BuildContext context) {
    context
        .findAncestorStateOfType<_MainShellPageState>()
        ?._scaffoldKey
        .currentState
        ?.openDrawer();
  }

  /// Opens the shared Notifications bottom sheet from any nested route inside [MainShellPage].
  static void openNotifications(BuildContext context) {
    final state = context.findAncestorStateOfType<_MainShellPageState>();
    if (state != null) {
      state._showNotificationsSheet(state.context);
    }
  }

  /// Reads the current unread notification state from the enclosing [MainShellPage].
  static bool hasUnreadNotifications(BuildContext context) {
    return context
            .findAncestorStateOfType<_MainShellPageState>()
            ?._hasUnreadNotifications ??
        false;
  }

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;
  bool _hasUnreadNotifications = true;
  final ValueNotifier<int> _shieldModeRequest = ValueNotifier<int>(1);

  /// Tabs are mounted lazily on first visit, then kept alive by IndexedStack.
  /// This avoids building all 5 tab pages + navigators right after login.
  final Set<int> _visitedTabs = <int>{};

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _visitedTabs.add(_currentIndex);
  }

  @override
  void dispose() {
    _shieldModeRequest.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (index == _currentIndex) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() {
      _currentIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _openShieldWithMode(int modeIndex) {
    _shieldModeRequest.value = modeIndex;
    _navigatorKeys[1].currentState?.popUntil((route) => route.isFirst);
    setState(() {
      _currentIndex = 1;
      _visitedTabs.add(1);
    });
  }

  void _openAuditProofFromDrawer() {
    setState(() {
      _currentIndex = 3;
      _visitedTabs.add(3);
    });
    // If the Policy tab is being mounted for the first time, its Navigator
    // only exists after this frame, so push once it is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigatorKeys[3].currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: context.read<EvaluationBloc>(),
            child: const AuditLogProofPage(),
          ),
        ),
      );
    });
  }

  void _showHowItWorksSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final maxHeight = MediaQuery.sizeOf(ctx).height * 0.82;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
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
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ctx.tr('howItWorks.subtitle'),
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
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
      },
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    if (_hasUnreadNotifications) {
      setState(() => _hasUnreadNotifications = false);
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final maxHeight = MediaQuery.sizeOf(ctx).height * 0.75;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ctx.tr('notifications.title'),
                    style: const TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _StepRow(
                    icon: Icons.verified_user_rounded,
                    title: ctx.tr('notifications.zeroPiiTitle'),
                    subtitle:
                        '${widget.user.institutionCode} • ${ctx.tr('notifications.zeroPiiBody')}',
                  ),
                  const SizedBox(height: 10),
                  _StepRow(
                    icon: Icons.lock_clock_rounded,
                    title: ctx.tr('notifications.vaultTtlTitle'),
                    subtitle: ctx.tr('notifications.vaultTtlBody'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _tabAppBarTitle(BuildContext context, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return context.tr('app.name');
      case 1:
        return context.tr('nav.shield');
      case 2:
        return context.tr('nav.vault');
      case 3:
        return context.tr('nav.policy');
      case 4:
      default:
        return context.tr('nav.settings');
    }
  }

  Widget _buildTabNavigator({
    required int tabIndex,
    required Widget rootBody,
  }) {
    if (!_visitedTabs.contains(tabIndex)) {
      return const SizedBox.shrink();
    }
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return Navigator(
      key: _navigatorKeys[tabIndex],
      onGenerateRoute: (settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (navContext) => Scaffold(
            appBar: runtimeConfig != null
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(72),
                    child: ListenableBuilder(
                      listenable: runtimeConfig,
                      builder: (ctx, _) => PrivagateAppBar(
                        title: _tabAppBarTitle(ctx, tabIndex),
                        isLiveStatus:
                            runtimeConfig.detectedSource == DataSourceType.live,
                        sourceType: runtimeConfig.detectedSource,
                        onMenuPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                        onNotificationPressed: () =>
                            _showNotificationsSheet(context),
                        hasUnreadNotifications: _hasUnreadNotifications,
                      ),
                    ),
                  )
                : PrivagateAppBar(
                    title: _tabAppBarTitle(navContext, tabIndex),
                    isLiveStatus: false,
                    onMenuPressed: () =>
                        _scaffoldKey.currentState?.openDrawer(),
                    onNotificationPressed: () =>
                        _showNotificationsSheet(context),
                    hasUnreadNotifications: _hasUnreadNotifications,
                  ),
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
              rootBody: HomeDashboardPage(
                user: widget.user,
                onNavigateTab: _onSelectTab,
                onOpenShieldMode: _openShieldWithMode,
                onOpenAuditProof: _openAuditProofFromDrawer,
              ),
            ),
            _buildTabNavigator(
              tabIndex: 1,
              rootBody: ShieldInputPage(
                user: widget.user,
                showAppBar: false,
                requestedModeIndex: _shieldModeRequest,
                onOpenVault: () => _onSelectTab(2),
              ),
            ),
            _buildTabNavigator(
              tabIndex: 2,
              rootBody: const VaultSessionPage(showAppBar: false),
            ),
            _buildTabNavigator(
              tabIndex: 3,
              rootBody: const EvaluationLabPage(),
            ),
            _buildTabNavigator(
              tabIndex: 4,
              rootBody: const GovControlPage(),
            ),
          ],
        ),
        bottomNavigationBar: CurvedBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onSelectTab,
          barColor: context.privagateColors.card,
          circleColor: context.privagateColors.card,
          activeIconColor: context.privagateColors.primaryAction,
          activeLabelColor: context.privagateColors.primaryAction,
          inactiveColor: context.privagateColors.mutedInk,
          notchRimColor: context.privagateColors.primaryAction,
          items: [
            CurvedNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: context.tr('nav.home'),
            ),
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.slateSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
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
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.slateMuted,
                    fontSize: 12.5,
                    height: 1.45,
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
