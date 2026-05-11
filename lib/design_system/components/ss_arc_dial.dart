import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/sharpening/sharpen_constants.dart';
import '../tokens.dart';

/// Visual state for [SsArcDial] (and [SsGlanceBar], imported from here).
/// Computed by the parent screen from the raw bevel reading + session
/// state, not derived inside the dial.
enum SsDialState { inBand, tooSteep, tooShallow, paused, lost }

/// Bevel-angle gauge — the centerpiece of the live Sharpen view. Wraps
/// a [CustomPainter] that draws a 240° arc dial (5°–35° display range
/// mapped onto a sweep from `-210°` to `+30°` in canvas coordinates),
/// tolerance band, target marker, tick marks with numeric labels, and a
/// triangular needle with a hollow hub. A LIVE BEVEL eyebrow + big
/// numeric readout + status line are overlaid on top of the arc.
///
/// Geometry mirrors `design/screens/09-sharpen.html`'s SVG verbatim
/// (logical 374×260 canvas, arc center at (187, 220), radius 150).
/// The painter scales the logical canvas uniformly to fit whatever
/// width the parent allocates; the dial preserves its 374:260 aspect
/// ratio.
///
/// Smoothing split (per `design/translation-notes.md` § 09):
///   - [currentDeg] — smoothed value, drives needle position.
///   - [rawDeg] — raw value, drives status-line delta magnitude.
///   - [state] — derived from raw by the parent, drives color.
///
/// Tap-to-pause: when [onTap] is provided, taps anywhere on the dial
/// fire it. Pass `null` while `state == SsDialState.lost` to make the
/// dial inert.
class SsArcDial extends StatelessWidget {
  const SsArcDial({
    super.key,
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.rawDeg,
    required this.state,
    this.onTap,
  });

  final double currentDeg;
  final double targetDeg;
  final double toleranceDeg;
  final double rawDeg;
  final SsDialState state;
  final VoidCallback? onTap;

  // Logical-canvas constants from 09-sharpen.html.
  static const double _logicalW = 374;
  static const double _logicalH = 260;
  static const double _arcCx = 187;
  static const double _arcCy = 220;
  static const double _arcR = 150;
  static const double _startDeg = -210;
  static const double _endDeg = 30;
  static const double _minRead = 5;
  static const double _maxRead = 35;

  // Vertical offset of the readout block from the top of the dial,
  // measured in logical pixels (matches `top: 130` in the prototype).
  static const double _readoutTop = 130;

  @override
  Widget build(BuildContext context) {
    final accentColor = _accentForState(state);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AspectRatio(
        aspectRatio: _logicalW / _logicalH,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = constraints.maxWidth / _logicalW;
            return Stack(
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<Color?>(
                    duration:
                        const Duration(milliseconds: kBandTransitionMs),
                    tween: ColorTween(end: accentColor),
                    builder: (context, animatedColor, _) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: _ArcDialPainter(
                          currentDeg: currentDeg,
                          targetDeg: targetDeg,
                          toleranceDeg: toleranceDeg,
                          needleColor: animatedColor ?? accentColor,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: _readoutTop * scale,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: _Readout(
                      currentDeg: currentDeg,
                      rawDeg: rawDeg,
                      targetDeg: targetDeg,
                      state: state,
                      scale: scale,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Color _accentForState(SsDialState state) {
    switch (state) {
      case SsDialState.inBand:
        return SsColors.signalGood;
      case SsDialState.tooSteep:
      case SsDialState.tooShallow:
        return SsColors.signalBad;
      case SsDialState.paused:
        return SsColors.inkMuted;
      case SsDialState.lost:
        return SsColors.hairline2;
    }
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.currentDeg,
    required this.rawDeg,
    required this.targetDeg,
    required this.state,
    required this.scale,
  });

  final double currentDeg;
  final double rawDeg;
  final double targetDeg;
  final SsDialState state;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final inBand = state == SsDialState.inBand;
    final isDimmed =
        state == SsDialState.paused || state == SsDialState.lost;
    final numberColor = isDimmed
        ? SsColors.inkMuted
        : (inBand ? SsColors.ink : SsColors.signalBad);
    final degreeColor = isDimmed
        ? SsColors.inkMuted
        : (inBand ? SsColors.inkMuted : SsColors.signalBad);

    final dev = rawDeg - targetDeg;
    final magnitude = dev.abs().toStringAsFixed(1);
    final sign = dev >= 0 ? '+' : '−';
    String label;
    Color labelColor;
    switch (state) {
      case SsDialState.inBand:
        label = 'IN BAND';
        labelColor = SsColors.signalGood;
      case SsDialState.tooSteep:
        label = 'TOO STEEP';
        labelColor = SsColors.signalBad;
      case SsDialState.tooShallow:
        label = 'TOO SHALLOW';
        labelColor = SsColors.signalBad;
      case SsDialState.paused:
        label = 'PAUSED';
        labelColor = SsColors.inkMuted;
      case SsDialState.lost:
        label = 'CONNECTION LOST';
        labelColor = SsColors.signalBad;
    }

    // Sizes from the prototype, scaled to the live canvas.
    final eyebrowSize = 11 * scale;
    final numberSize = 76 * scale;
    final degreeSize = 26 * scale;
    final statusSize = 13 * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'LIVE BEVEL',
          style: TextStyle(
            fontSize: eyebrowSize,
            fontWeight: FontWeight.w600,
            color: SsColors.inkMuted,
            letterSpacing: SsTracking.absoluteFor(
                SsTracking.kickerXl, eyebrowSize),
            height: 1.0,
          ),
        ),
        SizedBox(height: 4 * scale),
        TweenAnimationBuilder<Color?>(
          duration: const Duration(milliseconds: kBandTransitionMs),
          tween: ColorTween(end: numberColor),
          builder: (context, animatedNum, _) {
            return TweenAnimationBuilder<Color?>(
              duration: const Duration(milliseconds: kBandTransitionMs),
              tween: ColorTween(end: degreeColor),
              builder: (context, animatedDeg, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      currentDeg.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: numberSize,
                        fontWeight: FontWeight.w500,
                        color: animatedNum ?? numberColor,
                        fontFamily: SsFontFamily.mono,
                        fontFeatures: SsFontFamily.monoFeatures,
                        letterSpacing: SsTracking.absoluteFor(
                            SsTracking.displayLg, numberSize),
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: 4 * scale),
                    Text(
                      '°',
                      style: TextStyle(
                        fontSize: degreeSize,
                        color: animatedDeg ?? degreeColor,
                        fontFamily: SsFontFamily.mono,
                        height: 1.0,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        SizedBox(height: 4 * scale),
        TweenAnimationBuilder<Color?>(
          duration: const Duration(milliseconds: kBandTransitionMs),
          tween: ColorTween(end: labelColor),
          builder: (context, animatedLabelColor, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: statusSize,
                    fontWeight: FontWeight.w600,
                    color: animatedLabelColor ?? labelColor,
                    letterSpacing: SsTracking.absoluteFor(
                        SsTracking.kickerTight, statusSize),
                  ),
                ),
                SizedBox(width: 8 * scale),
                Text(
                  '$sign$magnitude°',
                  style: TextStyle(
                    fontSize: statusSize,
                    fontWeight: FontWeight.w500,
                    color: SsColors.inkMuted,
                    fontFamily: SsFontFamily.mono,
                    fontFeatures: SsFontFamily.monoFeatures,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ArcDialPainter extends CustomPainter {
  _ArcDialPainter({
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.needleColor,
  });

  final double currentDeg;
  final double targetDeg;
  final double toleranceDeg;
  final Color needleColor;

  // Logical canvas constants (kept in sync with [SsArcDial]).
  static const double _logicalW = SsArcDial._logicalW;
  static const double _arcCx = SsArcDial._arcCx;
  static const double _arcCy = SsArcDial._arcCy;
  static const double _arcR = SsArcDial._arcR;
  static const double _startDeg = SsArcDial._startDeg;
  static const double _endDeg = SsArcDial._endDeg;
  static const double _minRead = SsArcDial._minRead;
  static const double _maxRead = SsArcDial._maxRead;

  /// Map a bevel-angle reading to its canvas radial angle (degrees).
  double _angToDeg(double a) {
    return _startDeg +
        ((a - _minRead) / (_maxRead - _minRead)) * (_endDeg - _startDeg);
  }

  /// Polar → cartesian. [deg] is in canvas degrees (0 = right, increasing
  /// clockwise because the canvas y-axis points down).
  Offset _polar(double deg, double r) {
    final rad = deg * math.pi / 180.0;
    return Offset(_arcCx + math.cos(rad) * r, _arcCy + math.sin(rad) * r);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Uniformly scale the canvas so logical-pixel coords (374-wide)
    // map onto the allocated paint area.
    final scale = size.width / _logicalW;
    canvas.save();
    canvas.scale(scale);

    _drawBackgroundArc(canvas);
    _drawToleranceBand(canvas);
    _drawTicks(canvas);
    _drawTickLabels(canvas);
    _drawTargetMarker(canvas);
    _drawNeedle(canvas);
    _drawHub(canvas);

    canvas.restore();
  }

  void _drawBackgroundArc(Canvas canvas) {
    final rect = Rect.fromCircle(
        center: const Offset(_arcCx, _arcCy), radius: _arcR);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = SsColors.ink07;
    canvas.drawArc(
      rect,
      _startDeg * math.pi / 180,
      (_endDeg - _startDeg) * math.pi / 180,
      false,
      paint,
    );
  }

  void _drawToleranceBand(Canvas canvas) {
    final rect = Rect.fromCircle(
        center: const Offset(_arcCx, _arcCy), radius: _arcR);
    final bandLo = _angToDeg(targetDeg - toleranceDeg);
    final bandHi = _angToDeg(targetDeg + toleranceDeg);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = SsColors.signalGoodTint;
    canvas.drawArc(
      rect,
      bandLo * math.pi / 180,
      (bandHi - bandLo) * math.pi / 180,
      false,
      paint,
    );
  }

  void _drawTicks(Canvas canvas) {
    final majorPaint = Paint()
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = SsColors.ink55;
    final minorPaint = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..color = SsColors.ink18;

    for (int a = _minRead.toInt(); a <= _maxRead.toInt(); a++) {
      final isMajor = a % 5 == 0;
      final d = _angToDeg(a.toDouble());
      final inner = _polar(d, _arcR - (isMajor ? 14 : 7));
      final outer = _polar(d, _arcR);
      canvas.drawLine(inner, outer, isMajor ? majorPaint : minorPaint);
    }
  }

  void _drawTickLabels(Canvas canvas) {
    const labels = [5, 10, 15, 20, 25, 30, 35];
    final targetRounded = targetDeg.round();
    for (final a in labels) {
      final isTarget = a == targetRounded;
      final p = _polar(_angToDeg(a.toDouble()), _arcR - 30);
      final tp = TextPainter(
        text: TextSpan(
          text: '$a',
          style: TextStyle(
            fontFamily: SsFontFamily.mono,
            fontFeatures: SsFontFamily.monoFeatures,
            fontSize: 10,
            fontWeight: isTarget ? FontWeight.w700 : FontWeight.w500,
            color: isTarget ? SsColors.steelDeep : SsColors.ink42,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();
      tp.paint(
        canvas,
        Offset(p.dx - tp.width / 2, p.dy + 4 - tp.height / 2),
      );
    }
  }

  void _drawTargetMarker(Canvas canvas) {
    final d = _angToDeg(targetDeg);
    final start = _polar(d, _arcR + 12);
    final end = _polar(d, _arcR - 28);
    final dot = _polar(d, _arcR + 18);
    final linePaint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = SsColors.steelDeep;
    canvas.drawLine(start, end, linePaint);
    canvas.drawCircle(dot, 4, Paint()..color = SsColors.steelDeep);
  }

  void _drawNeedle(Canvas canvas) {
    final d = _angToDeg(currentDeg);
    final tip = _polar(d, _arcR + 4);
    final base1 = _polar(d + 90, 8);
    final base2 = _polar(d - 90, 8);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base1.dx, base1.dy)
      ..lineTo(base2.dx, base2.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = needleColor);
  }

  void _drawHub(Canvas canvas) {
    const center = Offset(_arcCx, _arcCy);
    canvas.drawCircle(center, 14, Paint()..color = SsColors.surface);
    canvas.drawCircle(
      center,
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = needleColor,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcDialPainter oldDelegate) =>
      oldDelegate.currentDeg != currentDeg ||
      oldDelegate.targetDeg != targetDeg ||
      oldDelegate.toleranceDeg != toleranceDeg ||
      oldDelegate.needleColor != needleColor;
}
