import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_logo_badge.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:privagate_mobile/injection_container.dart';

/// Minimalist Sovereign BankTech Navigation Drawer for PRIVAGATE.
///
/// Designed for instant scannability and low cognitive load:
/// - Clean Sovereign Navy identity header (brand + user + institution code)
/// - Single-line 48dp touch-target navigation items (no subtitle clutter)
/// - Lightweight compliance shortcuts & 3-way language selector
/// - Pinned Sign Out footer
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
    final c = context.privagateColors;
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return Drawer(
      width: 292,
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Minimal Sovereign Navy Header (matches web .sidebar #102235)
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                20,
                MediaQuery.paddingOf(context).top + 20,
                16,
                20,
              ),
              decoration: const BoxDecoration(
                color: AppColors.sovereignNavy,
                borderRadius: BorderRadiusDirectional.only(
                  topEnd: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PrivagateLogoBadge(
                        size: 36,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.tr('app.name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close menu',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.institutionCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Clean Single-Line Navigation & Preferences
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                children: [
                  _SectionLabel(context.tr('drawer.workspace')),
                  const SizedBox(height: 6),
                  _NavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: context.tr('drawer.homeTitle'),
                    selected: currentIndex == 0,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(0);
                    },
                  ),
                  _NavItem(
                    icon: Icons.shield_outlined,
                    activeIcon: Icons.shield_rounded,
                    label: context.tr('drawer.shieldTitle'),
                    selected: currentIndex == 1,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(1);
                    },
                  ),
                  // Rebuilds only when the vault count changes.
                  BlocSelector<ProtectionBloc, ProtectionState, int>(
                    selector: (state) => state.activeVaults.length,
                    builder: (context, count) {
                      return _NavItem(
                        icon: Icons.account_balance_wallet_outlined,
                        activeIcon: Icons.account_balance_wallet_rounded,
                        label: context.tr('drawer.vaultTitle'),
                        selected: currentIndex == 2,
                        badge: count > 0 ? '$count' : null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).pop();
                          onSelectTab(2);
                        },
                      );
                    },
                  ),
                  _NavItem(
                    icon: Icons.verified_user_outlined,
                    activeIcon: Icons.verified_user_rounded,
                    label: context.tr('drawer.policyTitle'),
                    selected: currentIndex == 3,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(3);
                    },
                  ),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    label: context.tr('drawer.settingsTitle'),
                    selected: currentIndex == 4,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onSelectTab(4);
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Divider(height: 1, color: AppColors.slateBorder),
                  ),

                  _ActionItem(
                    icon: Icons.fact_check_outlined,
                    label: context.tr('drawer.verifyAudit'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onOpenAuditProof();
                    },
                  ),
                  _ActionItem(
                    icon: Icons.help_outline_rounded,
                    label: context.tr('drawer.howItWorks'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      onShowHowItWorks();
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Divider(height: 1, color: c.hairlineBorder),
                  ),

                  const _LanguageHeader(),
                  const SizedBox(height: 8),
                  if (runtimeConfig != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ListenableBuilder(
                        listenable: runtimeConfig,
                        builder: (context, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _LanguageSelector(
                              activeCode: runtimeConfig.languageCode,
                              onSelected: (code) {
                                HapticFeedback.selectionClick();
                                runtimeConfig.updateLanguage(code);
                              },
                            ),
                            const SizedBox(height: 10),
                            _ThemeToggleTile(
                              isDark: runtimeConfig.isDarkMode,
                              onToggle: () {
                                HapticFeedback.selectionClick();
                                runtimeConfig.toggleThemeMode();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 3. Minimal Pinned Sign Out Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.hairlineBorder)),
              ),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: c.danger,
                  backgroundColor: c.dangerSoft,
                  minimumSize: const Size.fromHeight(46),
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
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageHeader extends StatelessWidget {
  const _LanguageHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'LANGUAGE',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: context.privagateColors.mutedInk,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          Text(
            'اللغة',
            maxLines: 1,
            softWrap: false,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: context.privagateColors.mutedInk,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: const ['Noto Sans Arabic', 'sans-serif'],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final isRtl = context.l10n.isRtl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        text,
        style: TextStyle(
          color: c.mutedInk,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: isRtl ? 0 : 0.7,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? c.accentSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    selected ? activeIcon : icon,
                    size: 21,
                    color: selected ? c.primaryAction : c.mutedInk,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected ? c.primaryAction : c.primaryInk,
                        fontSize: 14,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? c.primaryAction : AppColors.sovereignNavy,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge!,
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
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: c.mutedInk),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.primaryInk,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: c.mutedInk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final String activeCode;
  final ValueChanged<String> onSelected;

  const _LanguageSelector({
    required this.activeCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    const languages = [
      ('EN', 'English'),
      ('FR', 'Français'),
      ('AR', 'عربي'),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hairlineBorder),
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
                  color: isSelected ? c.primaryAction : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  lang.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : c.mutedInk,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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

class _ThemeToggleTile extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const _ThemeToggleTile({
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Material(
      color: c.surfaceSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.hairlineBorder),
          ),
          child: Row(
            children: [
              Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
                color: c.primaryAction,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isDark ? 'Dark mode' : 'Light mode',
                  style: TextStyle(
                    color: c.primaryInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                isDark ? Icons.toggle_on_rounded : Icons.toggle_off_outlined,
                size: 26,
                color: isDark ? c.accent : c.mutedInk,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
