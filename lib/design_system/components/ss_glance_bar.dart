import 'package:flutter/material.dart';

import '../../features/sharpening/sharpen_constants.dart';
import '../tokens.dart';
import 'ss_arc_dial.dart' show SsDialState;

/// Peripheral-vision band indicator. Sits below [SsArcDial]. Shows
/// `SHALLOW` / `STEEP` eyebrow labels above 11 vertical bars arranged on
/// an 11-column equal-fraction grid. The center bar (index 5) is the
/// target peg; the lit bar shifts left/right by one slot per degree of
/// deviation from target.
///
/// Geometry mirrors `design/screens/09-sharpen.html`'s glance-bar
/// block verbatim — 11 bars, `perSeg = 1.0°` resolution, live segment
/// 64 px tall, target segment 52 px, others 28 px, 5 px corner radius,
/// 10 px column gap, 16 px halo on the live segment.
///
/// Color logic (in JSX order):
///   - target peg (i == center)        → steelDeep
///   - lit bar (i == litIndex)         → signalGood (in band) / signalBad (out)
///   - "in-band region" (|i-center| ≤ tol/perSeg, excluding center & lit)
///                                     → goodTint40 (in band) / goodTint22 (out)
///   - trail bars (between center & lit, exclusive of endpoints)
///                                     → badTint32
///   - everything else                  → ink10
///   - paused                          → all bars inkMuted (uniform 28 px)
///   - lost                            → all bars hairline2 (uniform 28 px)
class SsGlanceBar extends StatelessWidget {
  const SsGlanceBar({
    super.key,
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.state,
  });

  final double currentDeg;
  final double targetDeg;
  final double toleranceDeg;
  final SsDialState state;

  static const int _barCount = 11;
  static const int _centerIndex = 5;

  // Per-segment deviation step. Matches `perSeg = 1.0` in the prototype:
  // each bar = 1° of deviation from target, so ±5 bars covers ±5°.
  static const double _perSeg = 1.0;

  static const double _liveHeight = 64;
  static const double _targetHeight = 52;
  static const double _defaultHeight = 28;
  static const double _columnGap = 10;
  static const double _barRadius = 5;

  int _litIndex() {
    final raw = _centerIndex + (currentDeg - targetDeg) / _perSeg;
    return raw.round().clamp(0, _barCount - 1);
  }

  bool _isInBandSeg(int i) =>
      (i - _centerIndex).abs() <= toleranceDeg / _perSeg;

  bool _isTrail(int i, int litIndex) =>
      (litIndex > _centerIndex && i > _centerIndex && i < litIndex) ||
      (litIndex < _centerIndex && i < _centerIndex && i > litIndex);

  Color _segmentColor(int i, int litIndex, bool inBand) {
    if (state == SsDialState.paused) return SsColors.inkMuted;
    if (state == SsDialState.lost) return SsColors.hairline2;
    if (i == _centerIndex) return SsColors.steelDeep;
    if (i == litIndex) {
      return inBand ? SsColors.signalGood : SsColors.signalBad;
    }
    if (_isInBandSeg(i)) {
      return inBand ? SsColors.goodTint40 : SsColors.goodTint22;
    }
    if (_isTrail(i, litIndex)) return SsColors.badTint32;
    return SsColors.ink10;
  }

  double _segmentHeight(int i, int litIndex) {
    if (state == SsDialState.paused || state == SsDialState.lost) {
      return _defaultHeight;
    }
    if (i == litIndex) return _liveHeight;
    if (i == _centerIndex) return _targetHeight;
    return _defaultHeight;
  }

  List<BoxShadow> _segmentShadow(int i, int litIndex, bool inBand) {
    if (state != SsDialState.inBand &&
        state != SsDialState.tooSteep &&
        state != SsDialState.tooShallow) {
      return const [];
    }
    if (i != litIndex) return const [];
    return inBand ? SsShadow.goodGlow : SsShadow.badGlow;
  }

  @override
  Widget build(BuildContext context) {
    final litIndex = _litIndex();
    final inBand = state == SsDialState.inBand;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrows(),
        SizedBox(height: 12),
        SizedBox(
          height: _liveHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (int i = 0; i < _barCount; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration:
                        const Duration(milliseconds: kBarTransitionMs),
                    curve: Curves.linear,
                    height: _segmentHeight(i, litIndex),
                    decoration: BoxDecoration(
                      color: _segmentColor(i, litIndex, inBand),
                      borderRadius: BorderRadius.circular(_barRadius),
                      boxShadow: _segmentShadow(i, litIndex, inBand),
                    ),
                  ),
                ),
                if (i < _barCount - 1) const SizedBox(width: _columnGap),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Eyebrows extends StatelessWidget {
  const _Eyebrows();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: SsFontSize.metaLg,
      fontWeight: FontWeight.w600,
      color: SsColors.inkSoft,
      letterSpacing: SsFontSize.metaLg * SsTracking.kickerXl,
    );
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('SHALLOW', style: style),
        Text('STEEP', style: style),
      ],
    );
  }
}
