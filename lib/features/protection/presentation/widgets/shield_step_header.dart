import 'package:flutter/material.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_motion.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';

/// Sleek 6-step horizontal progress header for the guided Shield pipeline.
class ShieldStepHeader extends StatelessWidget {
  final int currentStep; // 1..6
  final bool canNavigate;
  final ValueChanged<int> onStepTapped;

  const ShieldStepHeader({
    super.key,
    required this.currentStep,
    required this.canNavigate,
    required this.onStepTapped,
  });

  String _stepTitle(BuildContext context, int step) {
    switch (step) {
      case 1:
        return context.tr('shield.step1Title');
      case 2:
        return context.tr('shield.step2Title');
      case 3:
        return context.tr('shield.step3Title');
      case 4:
        return context.tr('shield.step4Title');
      case 5:
        return context.tr('shield.step5Title');
      case 6:
      default:
        return context.tr('shield.step6Title');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.privagateColors;
    final clamped = currentStep.clamp(1, 6);
    final progress = clamped / 6.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '$clamped / 6 • ${_stepTitle(context, clamped)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.primaryInk,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(6, (i) {
                final stepNumber = i + 1;
                final isCompleted = stepNumber < clamped;
                final isCurrent = stepNumber == clamped;
                final allowTap = canNavigate && stepNumber < clamped;

                return Padding(
                  padding: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 4),
                  child: GestureDetector(
                    onTap: allowTap ? () => onStepTapped(stepNumber) : null,
                    child: AnimatedContainer(
                      duration: AppMotion.duration(
                        context,
                        AppMotion.stepProgress,
                      ),
                      curve: AppMotion.easeOutCubic,
                      width: isCurrent ? 20 : 8,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? c.verified
                            : (isCurrent ? c.primaryAction : c.hairlineBorder),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                ColoredBox(
                  color: c.hairlineBorder,
                  child: const SizedBox.expand(),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: AppMotion.duration(context, AppMotion.stepProgress),
                  curve: AppMotion.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      widthFactor: value,
                      alignment: AlignmentDirectional.centerStart,
                      child: ColoredBox(
                        color: clamped == 6 ? c.verified : c.primaryAction,
                        child: const SizedBox.expand(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
