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
/// - Deep navy-to-cobalt gradient header with ambient glow, PRIVAGATE emblem,
///   glassmorphic user/institution card, and compliance + engine status pills.
/// - Color-coded 4-tab workspace navigation synced with `CurvedBottomNavBar`.
/// - Grouped compliance shortcuts card (Zero-PII Audit Proof & How It Works).
/// - Gradient-active Language selector (`EN | FR | عربي`).
/// - Pinned soft-crimson Sign Out footer action.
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

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'PG';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return Drawer(
      backgroundColor: AppColors.slateSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Rich Sovereign Gradient Header with Ambient Glows
            ClipRRect(
              borderRadius: const BorderRadiusDirectional.only(
                topEnd: Radius.circular(28),
                bottomStart: Radius.circular(24),
                bottomEnd: Radius.circular(24),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.sovereignNavy,
                      AppColors.sovereignNavyLight,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Subtle Cobalt & Emerald ambient glow accents
                    Positioned(
                      top: -36,
                      right: -28,
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.protectionCobalt
                              .withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -44,
                      left: -24,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.safeEmerald.withValues(alpha: 0.14),
                        ),
                      ),
                    ),

                    // Header foreground content
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        MediaQuery.of(context).padding.top + 18,
                        16,
                        18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Image.asset(
                                    'assets/icon/app_icon_rounded.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const ColoredBox(
                                      color: AppColors.sovereignNavy,
                                      child: Icon(
                                        Icons.shield_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                  ),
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
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                    Text(
                                      context.tr('app.tagline'),
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11.5,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Material(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => Navigator.of(context).pop(),
                                  child: const SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: Colors.white70,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Glassmorphic User & Institution Identity Card
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.protectionCobalt
                                        .withValues(alpha: 0.28),
                                    border: Border.all(
                                      color: AppColors.protectionCobalt
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _initialsFor(user.name),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.protectionCobalt
                                                  .withValues(alpha: 0.35),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: Colors.white
                                                    .withValues(alpha: 0.2),
                                              ),
                                            ),
                                            child: Text(
                                              user.institutionCode,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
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
                                          fontSize: 10.5,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Engine Status + Law 18-07 & 25-11 Compliance Badge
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
                                  color: AppColors.safeEmerald
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.safeEmerald
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 12,
                                      color: AppColors.safeEmerald,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        context.tr('app.compliance'),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Scrollable Color-Coded Navigation & Preferences Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                children: [
                  _DrawerSectionLabel(context.tr('drawer.workspace')),
                  const SizedBox(height: 8),
                  _DrawerNavTile(
                    icon: Icons.shield_outlined,
                    activeIcon: Icons.shield_rounded,
                    accentColor: AppColors.protectionCobalt,
                    title: context.tr('drawer.shieldTitle'),
                    subtitle: context.tr('drawer.shieldSubtitle'),
                    selected: currentIndex == 0,
                    onTap: () {
                      HapticFeedback.selectionClick();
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
                        accentColor: AppColors.protectionCobalt,
                        title: context.tr('drawer.vaultTitle'),
                        subtitle: context.tr('drawer.vaultSubtitle'),
                        selected: currentIndex == 1,
                        badgeText: count > 0 ? '$count' : null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).pop();
                          onSelectTab(1);
                        },
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.verified_user_outlined,
                    activeIcon: Icons.verified_user_rounded,
                    accentColor: AppColors.protectionCobalt,
                    title: context.tr('drawer.policyTitle'),
                    subtitle: context.tr('drawer.policySubtitle'),
                    selected: currentIndex == 2,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(2);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    accentColor: AppColors.protectionCobalt,
                    title: context.tr('drawer.settingsTitle'),
                    subtitle: context.tr('drawer.settingsSubtitle'),
                    selected: currentIndex == 3,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(3);
                    },
                  ),

                  const SizedBox(height: 14),
                  _DrawerSectionLabel(context.tr('drawer.complianceHelp')),
                  const SizedBox(height: 8),

                  // Grouped Compliance & Help Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Column(
                      children: [
                        _DrawerActionTile(
                          icon: Icons.fact_check_outlined,
                          accentColor: AppColors.safeEmerald,
                          title: context.tr('drawer.verifyAudit'),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop();
                            onOpenAuditProof();
                          },
                        ),
                        const Divider(
                          height: 1,
                          indent: 52,
                          color: AppColors.slateBorder,
                        ),
                        _DrawerActionTile(
                          icon: Icons.help_outline_rounded,
                          accentColor: AppColors.protectionCobalt,
                          title: context.tr('drawer.howItWorks'),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop();
                            onShowHowItWorks();
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Language Selector (`EN | FR | عربي`)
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

            // 4. Pinned Soft-Crimson Sign Out Footer
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.slateBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.riskCrimsonSoft,
                      foregroundColor: AppColors.riskCrimson,
                      side: BorderSide(
                        color: AppColors.riskCrimson.withValues(alpha: 0.35),
                      ),
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                      context.read<AuthBloc>().add(const AuthLogoutRequested());
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(
                      context.tr('drawer.signOut'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.slateMuted,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.85,
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final bool selected;
  final String? badgeText;
  final VoidCallback onTap;

  const _DrawerNavTile({
    required this.icon,
    required this.activeIcon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  // Leading active accent bar
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: selected ? 3.5 : 0,
                    height: selected ? 26 : 0,
                    margin: EdgeInsetsDirectional.only(end: selected ? 8 : 0),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  // Color-coded icon badge
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: selected
                          ? accentColor
                          : accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      selected ? activeIcon : icon,
                      size: 20,
                      color: selected ? Colors.white : accentColor,
                    ),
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
                                ? AppColors.sovereignNavy
                                : AppColors.slateInk,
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
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badgeText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerActionTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final VoidCallback onTap;

  const _DrawerActionTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: accentColor),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.sovereignNavy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.slateMuted,
            ),
          ],
        ),
      ),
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
        borderRadius: BorderRadius.circular(13),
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
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8.5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.sovereignNavy
                      : Colors.transparent,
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
