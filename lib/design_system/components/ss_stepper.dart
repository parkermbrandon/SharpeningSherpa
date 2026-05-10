import 'package:flutter/material.dart';

import '../tokens.dart';

/// − / numeric / + stepper used by Pre-session for the target angle.
/// Generic over `double` values; pass [format] to control display
/// (e.g. trailing "°", padding, fixed decimals).
class SsStepper extends StatelessWidget {
  const SsStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.format,
  });

  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) {
    final canDec = value > min;
    final canInc = value < max;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: SsColors.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: Border.all(color: SsColors.hairline),
      ),
      child: Row(
        children: [
          _StepperButton(
            icon: Icons.remove,
            enabled: canDec,
            onTap: () => onChanged(
                (value - step).clamp(min, max)),
          ),
          Expanded(
            child: Center(
              child: Text(
                format(value),
                style: TextStyle(
                  fontSize: SsFontSize.numMd,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.numMd),
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: canInc,
            onTap: () => onChanged(
                (value + step).clamp(min, max)),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SsColors.surfaceSunk,
          borderRadius: BorderRadius.circular(SsRadius.md2),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? SsColors.ink : SsColors.inkSoft,
        ),
      ),
    );
  }
}
