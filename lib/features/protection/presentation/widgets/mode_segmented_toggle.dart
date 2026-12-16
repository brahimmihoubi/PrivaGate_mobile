import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// 3-way Protection Level selector matching PRIVAGATE SRS Section 4.5 & Screen 1:
/// `Personal` | `Financial` | `Strict`.
class ModeSegmentedToggle extends StatelessWidget {
  final ProtectionMode selectedMode;
  final ValueChanged<ProtectionMode> onChanged;

  const ModeSegmentedToggle({
    super.key,
    required this.selectedMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _LevelButton(
              label: context.tr('shield.levelPersonal'),
              icon: Icons.person_outline_rounded,
              selected: selectedMode == ProtectionMode.personal,
              onTap: () => onChanged(ProtectionMode.personal),
            ),
            const SizedBox(width: 8),
            _LevelButton(
              label: context.tr('shield.levelFinancial'),
              icon: Icons.account_balance_outlined,
              selected: selectedMode == ProtectionMode.financial,
              onTap: () => onChanged(ProtectionMode.financial),
            ),
            const SizedBox(width: 8),
            _LevelButton(
              label: context.tr('shield.levelStrict'),
              icon: Icons.shield_outlined,
              selected: selectedMode == ProtectionMode.strict,
              onTap: () => onChanged(ProtectionMode.strict),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _descriptionFor(context, selectedMode),
          style: TextStyle(
            color: c.mutedInk,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  String _descriptionFor(BuildContext context, ProtectionMode mode) {
    switch (mode) {
      case ProtectionMode.personal:
        return context.tr('shield.descPersonal');
      case ProtectionMode.financial:
        return context.tr('shield.descFinancial');
      case ProtectionMode.strict:
        return context.tr('shield.descStrict');
    }
  }
}

class _LevelButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _LevelButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? c.primaryAction : c.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? c.primaryAction : c.hairlineBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : c.primaryInk,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : c.primaryInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
