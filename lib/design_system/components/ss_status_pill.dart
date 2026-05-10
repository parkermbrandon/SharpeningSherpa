import 'package:flutter/material.dart';

import '../tokens.dart';

enum SsPillTone { neutral, good, warn, bad, steel, brass }

class SsStatusPill extends StatelessWidget {
  const SsStatusPill({
    super.key,
    required this.label,
    this.tone = SsPillTone.neutral,
    this.mono = false,
  });

  final String label;
  final SsPillTone tone;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      SsPillTone.neutral => (SsColors.ink05, SsColors.ink2),
      SsPillTone.good => (SsColors.signalGoodTint, SsColors.signalGood),
      SsPillTone.warn => (SsColors.warnTint, SsColors.signalWarn),
      SsPillTone.bad => (SsColors.badTint32, SsColors.signalBad),
      SsPillTone.steel => (SsColors.steelTint, SsColors.steelDeep),
      SsPillTone.brass => (SsColors.brassTint, SsColors.brass),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: SsFontSize.caption,
          fontWeight: FontWeight.w600,
          color: fg,
          fontFamily: mono ? SsFontFamily.mono : SsFontFamily.ui,
          fontFeatures: mono ? SsFontFamily.monoFeatures : null,
        ),
      ),
    );
  }
}
