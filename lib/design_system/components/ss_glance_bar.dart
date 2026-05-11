import 'package:flutter/material.dart';

import '../../features/sharpening/sharpen_constants.dart';
import '../tokens.dart';
import 'ss_arc_dial.dart' show SsDialState;

/// Compact "lit-bar" indicator below the [SsArcDial]. 21 vertical bars
/// in a row; index 10 is the target peg. The "lit" bar shows where the
/// current reading sits relative to target — bars between center and
/// the lit one form a "trail" tint when out of band.
///
/// Bar resolution: each bar represents `tolerance / 5` (~0.2°) of
/// band-width, so ±10 bars covers the full ±5×tolerance range.
///
/// Color logic mirrors [SsArcDial]:
///   - [SsDialState.inBand]   — only center peg + lit bar are colored.
///   - [SsDialState.tooSteep]
///   / [SsDialState.tooShallow] — lit bar + trail bars colored signalBad.
///   - [SsDialState.paused]   — all bars dim to inkMuted.
///   - [SsDialState.lost]     — all bars dim to hairline2.
class SsGlanceBar extends StatelessWidget {
  const SsGlanceBar({
    super.key,
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.state,
    this.height = 36,
  });

  final double currentDeg;
  final double targetDeg;
  final double toleranceDeg;
  final SsDialState state;
  final double height;

  static const int _barCount = 21;
  static const int _centerIndex = 10;

  int _litIndex() {
    final raw = ((currentDeg - targetDeg) / toleranceDeg) * 5;
    return raw.round().clamp(-10, 10) + _centerIndex;
  }

  @override
  Widget build(BuildContext context) {
    final lit = _litIndex();
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List<Widget>.generate(_barCount, (i) {
          final descriptor = _descriptorForBar(i, lit);
          return AnimatedContainer(
            duration: const Duration(milliseconds: kBandTransitionMs),
            width: 6,
            height: descriptor.height,
            decoration: BoxDecoration(
              color: descriptor.color,
              borderRadius: BorderRadius.circular(3),
              boxShadow: descriptor.shadow,
            ),
          );
        }),
      ),
    );
  }

  _BarDescriptor _descriptorForBar(int i, int lit) {
    final isCenter = i == _centerIndex;
    final isLit = i == lit;

    // Paused / lost dim everything uniformly.
    if (state == SsDialState.paused) {
      return _BarDescriptor(
        color: SsColors.inkMuted,
        height: isCenter ? height : height * 0.55,
        shadow: const [],
      );
    }
    if (state == SsDialState.lost) {
      return _BarDescriptor(
        color: SsColors.hairline2,
        height: isCenter ? height : height * 0.55,
        shadow: const [],
      );
    }

    final inBand = state == SsDialState.inBand;

    // Trail logic: when out of band, bars between center and lit
    // (inclusive of neither endpoint) take a soft tint.
    final isTrail = !inBand &&
        ((i > _centerIndex && i < lit) || (i < _centerIndex && i > lit));

    Color color;
    List<BoxShadow> shadow = const [];
    double h = height * 0.55;

    if (isCenter) {
      color = SsColors.steelDeep;
      h = height;
    } else if (isLit) {
      color = inBand ? SsColors.signalGood : SsColors.signalBad;
      h = height;
      shadow = inBand ? SsShadow.goodGlow : SsShadow.badGlow;
    } else if (isTrail) {
      color = SsColors.badTint32;
    } else {
      color = SsColors.hairline2;
    }
    return _BarDescriptor(color: color, height: h, shadow: shadow);
  }
}

class _BarDescriptor {
  const _BarDescriptor({
    required this.color,
    required this.height,
    required this.shadow,
  });
  final Color color;
  final double height;
  final List<BoxShadow> shadow;
}
