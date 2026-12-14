import 'package:flutter/material.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _LevelButton(
              mode: ProtectionMode.personal,
              icon: Icons.person_outline_rounded,
              selected: selectedMode == ProtectionMode.personal,
              onTap: () => onChanged(ProtectionMode.personal),
            ),
            const SizedBox(width: 8),
            _LevelButton(
              mode: ProtectionMode.financial,
              icon: Icons.account_balance_outlined,
              selected: selectedMode == ProtectionMode.financial,
              onTap: () => onChanged(ProtectionMode.financial),
            ),
            const SizedBox(width: 8),
            _LevelButton(
              mode: ProtectionMode.strict,
              icon: Icons.shield_outlined,
              selected: selectedMode == ProtectionMode.strict,
              onTap: () => onChanged(ProtectionMode.strict),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _descriptionFor(selectedMode),
          style: const TextStyle(
            color: AppColors.slateMuted,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  String _descriptionFor(ProtectionMode mode) {
    switch (mode) {
      case ProtectionMode.personal:
        return 'Protects names, addresses, Algerian phone numbers, emails, and DOB.';
      case ProtectionMode.financial:
        return 'Protects personal PII plus RIB/RIP, CCP, NIF, NIN, and payment cards while preserving DZD amounts & dates.';
      case ProtectionMode.strict:
        return 'Extended protection masking indirect identifiers, amounts, and dates — flags over-masking utility warnings.';
    }
  }
}

class _LevelButton extends StatelessWidget {
  final ProtectionMode mode;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _LevelButton({
    required this.mode,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.sovereignNavy : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.sovereignNavy : AppColors.slateBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.sovereignNavy,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  mode.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.sovereignNavy,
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
