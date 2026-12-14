import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/source_status_badge.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Modern Sovereign BankTech Navigation Drawer for PRIVAGATE.
///
/// Houses:
/// - Institution & user profile header with compliance & engine status pills.
/// - Primary 4-tab navigation menu synced with `CurvedBottomNavBar`.
/// - Quick compliance shortcuts (Zero-PII Audit Proof & How It Works).
/// - Language selector (`EN | FR | عربي`) moved out of the AppBar for a cleaner header.
/// - Pinned Sign Out footer action.
class PrivagateDrawer extends StatelessWidget {
  final AuthUser user;
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenAuditProof;
  final VoidCallback onShowHowItWorks;

  const PrivagateDrawer({
    super.key,
    required this.user,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onOpenAuditProof,
    required this.onShowHowItWorks,
  });

  @override
  Widget build(BuildContext context) {
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return Drawer(
      backgroundColor: AppColors.slateSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Sovereign Navy Header Card
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 20,
                20,
                18,
              ),
              decoration: const BoxDecoration(
                color: AppColors.sovereignNavy,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(24),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.protectionCobalt
                              .withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.protectionCobalt
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('app.name'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              context.tr('app.tagline'),
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // User & Institution Identity Pill
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.sovereignNavyLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.protectionCobalt
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                user.institutionCode,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${user.institutionName} • ${user.ipRange}',
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Engine Status + Law 18-07 & 25-11 Badge
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (runtimeConfig != null)
                        ListenableBuilder(
                          listenable: runtimeConfig,
                          builder: (context, _) => SourceStatusBadge(
                            source: runtimeConfig.detectedSource,
                          ),
                        )
                      else
                        const SourceStatusBadge(
                          source: DataSourceType.mockFallback,
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          context.tr('app.compliance'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Scrollable Navigation & Preferences Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                children: [
                  _DrawerSectionLabel(context.tr('drawer.workspace')),
                  const SizedBox(height: 6),
                  _DrawerNavTile(
                    icon: Icons.shield_outlined,
                    activeIcon: Icons.shield_rounded,
                    title: context.tr('drawer.shieldTitle'),
                    subtitle: context.tr('drawer.shieldSubtitle'),
                    selected: currentIndex == 0,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectTab(0);
                    },
                  ),
                  BlocBuilder<ProtectionBloc, ProtectionState>(
                    builder: (context, protState) {
                      final count = protState.activeVaults.length;
                      return _DrawerNavTile(
                        icon: Icons.account_balance_wallet_outlined,
                        activeIcon: Icons.account_balance_wallet_rounded,
                        title: context.tr('drawer.vaultTitle'),
                        subtitle: context.tr('drawer.vaultSubtitle'),
                        selected: currentIndex == 1,
                        badgeText: count > 0 ? '$count' : null,
                        onTap: () {
                          Navigator.of(context).pop();
                          onSelectTab(1);
                        },
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.verified_user_outlined,
                    activeIcon: Icons.verified_user_rounded,
                    title: context.tr('drawer.policyTitle'),
                    subtitle: context.tr('drawer.policySubtitle'),
                    selected: currentIndex == 2,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectTab(2);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    title: context.tr('drawer.settingsTitle'),
                    subtitle: context.tr('drawer.settingsSubtitle'),
                    selected: currentIndex == 3,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectTab(3);
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: AppColors.slateBorder),
                  ),

                  _DrawerSectionLabel(context.tr('drawer.complianceHelp')),
                  const SizedBox(height: 6),
                  _DrawerActionTile(
                    icon: Icons.fact_check_outlined,
                    title: context.tr('drawer.verifyAudit'),
                    onTap: () {
                      Navigator.of(context).pop();
                      onOpenAuditProof();
                    },
                  ),
                  _DrawerActionTile(
                    icon: Icons.help_outline_rounded,
                    title: context.tr('drawer.howItWorks'),
                    onTap: () {
                      Navigator.of(context).pop();
                      onShowHowItWorks();
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: AppColors.slateBorder),
                  ),

                  // 3. Language Selector (Moved cleanly from AppBar)
                  _DrawerSectionLabel(context.tr('drawer.language')),
                  const SizedBox(height: 8),
                  if (runtimeConfig != null)
                    ListenableBuilder(
                      listenable: runtimeConfig,
                      builder: (context, _) => _DrawerLanguageSelector(
                        activeCode: runtimeConfig.languageCode,
                        onSelected: (code) {
                          HapticFeedback.selectionClick();
                          runtimeConfig.updateLanguage(code);
                        },
                      ),
                    ),
                ],
              ),
            ),

            // 4. Pinned Sign Out Footer
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.slateBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.riskCrimson,
                      side: BorderSide(
                        color: AppColors.riskCrimson.withValues(alpha: 0.4),
                      ),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                      context.read<AuthBloc>().add(const AuthLogoutRequested());
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(context.tr('drawer.signOut')),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('app.version'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.slateMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  final String text;

  const _DrawerSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.slateMuted,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final String subtitle;
  final bool selected;
  final String? badgeText;
  final VoidCallback onTap;

  const _DrawerNavTile({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected
            ? AppColors.protectionCobaltSoft
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  size: 21,
                  color: selected
                      ? AppColors.protectionCobalt
                      : AppColors.sovereignNavy,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: selected
                              ? AppColors.protectionCobalt
                              : AppColors.sovereignNavy,
                          fontSize: 13.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.slateMuted,
                          fontSize: 11.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sovereignNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, size: 20, color: AppColors.sovereignNavy),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.sovereignNavy,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: AppColors.slateMuted,
      ),
      onTap: onTap,
    );
  }
}

class _DrawerLanguageSelector extends StatelessWidget {
  final String activeCode;
  final ValueChanged<String> onSelected;

  const _DrawerLanguageSelector({
    required this.activeCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const languages = [
      ('EN', 'English'),
      ('FR', 'Français'),
      ('AR', 'عربي'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: languages.map((lang) {
          final isSelected = activeCode == lang.$1;
          return Expanded(
            child: InkWell(
              onTap: () => onSelected(lang.$1),
              borderRadius: BorderRadius.circular(9),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.sovereignNavy : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  lang.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.slateMuted,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
