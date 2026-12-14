import 'package:flutter/material.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/protection_result.dart';

/// Sensitivity mode toggle: `Balanced` (Default) vs. `Strict / Over-Mask` (SRS FR-4).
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
        SegmentedButton<ProtectionMode>(
          segments: const [
            ButtonSegment<ProtectionMode>(
              value: ProtectionMode.balanced,
              label: Text('Balanced'),
              icon: Icon(Icons.balance_rounded, size: 18),
            ),
            ButtonSegment<ProtectionMode>(
              value: ProtectionMode.strict,
              label: Text('Strict / Over-Mask'),
              icon: Icon(Icons.gpp_maybe_rounded, size: 18),
            ),
          ],
          selected: {selectedMode},
          onSelectionChanged: (selection) => onChanged(selection.first),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return selectedMode == ProtectionMode.balanced
                    ? AppColors.protectionCobaltSoft
                    : AppColors.warningAmberSoft;
              }
              return Colors.white;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return selectedMode == ProtectionMode.balanced
                    ? AppColors.protectionCobalt
                    : AppColors.warningAmber;
              }
              return AppColors.slateMuted;
            }),
            side: WidgetStateProperty.all(
              const BorderSide(color: AppColors.slateBorder),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          selectedMode == ProtectionMode.balanced
              ? 'High PII recall (RIB, CCP, NIF, NIN, Luhn, FR/AR) while preserving DZD amounts & dates for AI utility.'
              : 'Aggressively masks DZD amounts & dates — triggers over-masking warnings to demonstrate utility loss.',
          style: const TextStyle(
            color: AppColors.slateMuted,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
