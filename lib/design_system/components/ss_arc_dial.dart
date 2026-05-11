import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/sharpening/sharpen_constants.dart';
import '../tokens.dart';

/// Visual state for [SsArcDial] (and [SsGlanceBar], imported from here).
/// Computed by the parent screen from the raw bevel reading + session
/// state, not derived inside the dial.
enum SsDialState { inBand, tooSteep, tooShallow, paused, lost }

/// Half-circle bevel-angle gauge — the centerpiece of the live Sharpen
/// view. Draws an outer arc spanning `minDeg`–`maxDeg`, major + minor
/// ticks, the tolerance band as a tinted arc segment, a target marker,
/// and a needle at `currentDeg`. Numeric readout and status-line text
/// render below the arc.
///
/// Smoothing split (per `design/translation-notes.md` § 09):
///   - [currentDeg] — smoothed value, drives the needle position so it
///     doesn't twitch.
///   - [rawDeg] — raw value, drives the magnitude shown on the status
///     line ("TOO STEEP +N.N°") so the user gets fast deviation feedback.
///   - [state] — also derived from raw by the parent, drives color.
///
/// Tap-to-pause: when [onTap] is provided, taps anywhere on the dial
/// fire it. The parent uses this to toggle pause. While `state` is
/// [SsDialState.lost] the parent should pass `null` (or a no-op) for
/// [onTap] — see kickoff §4 "Tap-dial while _isLost: inert".
class SsArcDial extends StatelessWidget {
  const SsArcDial({
    super.key,
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.rawDeg,
    required this.state,
    this.minDeg = 5,
    this.maxDeg = 35,
    this.onTap,
  });

  /// Smoothed angle — the needle is drawn at this value.
  final double currentDeg;

  /// Configured target angle from the knife profile.
  final double targetDeg;

  /// Configured tolerance half-width (`kToleranceDeg`).
  final double toleranceDeg;

  /// Raw, un-smoothed reading — used only for the status-line magnitude.
  final double rawDeg;

  final SsDialState state;
  final double minDeg;
  final double maxDeg;

  /// Tap handler. The parent owns pause toggling.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = _accentForState(state);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AspectRatio(
        // Half-circle dial = 2:1 width:height. Reserve room beneath for
        // the readout + status line; the painter only consumes the upper
        // half, so we add a fixed gap below.
        aspectRatio: 2,
        child: Column(
          children: [
            Expanded(
              child: TweenAnimationBuilder<Color?>(
                duration: const Duration(milliseconds: kBandTransitionMs),
                tween: ColorTween(end: accentColor),
                builder: (context, animatedColor, _) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: _ArcDialPainter(
                      currentDeg: currentDeg,
                      targetDeg: targetDeg,
                      toleranceDeg: toleranceDeg,
                      minDeg: minDeg,
                      maxDeg: maxDeg,
                      needleColor: animatedColor ?? accentColor,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _Readout(currentDeg: currentDeg),
            const SizedBox(height: 6),
            _StatusLine(
              state: state,
              rawDeg: rawDeg,
              targetDeg: targetDeg,
            ),
          ],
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
  const _Readout({required this.currentDeg});
  final double currentDeg;

  @override
  Widget build(BuildContext context) {
    final text = currentDeg.toStringAsFixed(1);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: SsFontSize.num2xl,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
            fontFamily: SsFontFamily.mono,
            fontFeatures: SsFontFamily.monoFeatures,
            letterSpacing: SsTracking.absoluteFor(
                SsTracking.tight3, SsFontSize.num2xl),
            height: 1.0,
          ),
        ),
        const SizedBox(width: 4),
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            '°',
            style: TextStyle(
              fontSize: SsFontSize.h2,
              color: SsColors.inkMuted,
              fontFamily: SsFontFamily.mono,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.state,
    required this.rawDeg,
    required this.targetDeg,
  });
  final SsDialState state;
  final double rawDeg;
  final double targetDeg;

  @override
  Widget build(BuildContext context) {
    final dev = rawDeg - targetDeg;
    final magnitude = dev.abs().toStringAsFixed(1);
    String text;
    Color color;
    switch (state) {
      case SsDialState.inBand:
        text = 'IN BAND';
        color = SsColors.signalGood;
      case SsDialState.tooSteep:
        text = 'TOO STEEP +$magnitude°';
        color = SsColors.signalBad;
      case SsDialState.tooShallow:
        // Real minus sign U+2212, not a hyphen — matches design copy.
        text = 'TOO SHALLOW −$magnitude°';
        color = SsColors.signalBad;
      case SsDialState.paused:
        text = 'PAUSED';
        color = SsColors.inkMuted;
      case SsDialState.lost:
        text = 'CONNECTION LOST';
        color = SsColors.signalBad;
    }
    return TweenAnimationBuilder<Color?>(
      duration: const Duration(milliseconds: kBandTransitionMs),
      tween: ColorTween(end: color),
      builder: (context, animatedColor, _) {
        return Text(
          text,
          style: TextStyle(
            fontSize: SsFontSize.label,
            fontWeight: FontWeight.w700,
            color: animatedColor ?? color,
            letterSpacing: SsTracking.absoluteFor(
                SsTracking.kicker, SsFontSize.label),
          ),
        );
      },
    );
  }
}

class _ArcDialPainter extends CustomPainter {
  _ArcDialPainter({
    required this.currentDeg,
    required this.targetDeg,
    required this.toleranceDeg,
    required this.minDeg,
    required this.maxDeg,
    required this.needleColor,
  });

  final double currentDeg;
  final double targetDeg;
  final double toleranceDeg;
  final double minDeg;
  final double maxDeg;
  final Color needleColor;

  /// Map a degrees value to its on-canvas radial angle. The dial is a
  /// half-circle: `minDeg` is at the left (canvas pi), `maxDeg` is at
  /// the right (canvas 0). Linear interpolation in between.
  double _angleForDeg(double deg) {
    final t = ((deg - minDeg) / (maxDeg - minDeg)).clamp(0.0, 1.0);
    return math.pi - t * math.pi;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The painter draws into a half-circle whose flat side is the bottom
    // of the canvas. Center is bottom-middle, radius fills the height.
    final center = Offset(size.width / 2, size.height);
    final radius = math.min(size.width / 2, size.height) - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Tolerance band — filled arc segment at signalGood @ 12% alpha.
    final bandStart = _angleForDeg(targetDeg + toleranceDeg);
    final bandEnd = _angleForDeg(targetDeg - toleranceDeg);
    // arcTo expects a positive sweep for clockwise drawing. Our
    // _angleForDeg maps higher degrees to smaller canvas angles, so the
    // start angle is numerically smaller than the end angle (e.g.
    // target=20, tol=1 → bandStart≈π·(15/30)·... → smaller; bandEnd → larger).
    // Canvas Y is flipped, but we render with the sweep direction the
    // arithmetic gives us (positive sweep, drawn clockwise on screen).
    final bandPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, bandStart, bandEnd - bandStart, false)
      ..close();
    canvas.drawPath(
      bandPath,
      Paint()..color = SsColors.signalGood.withValues(alpha: 0.12),
    );

    // Outer arc — hairline2 stroke, half-circle from minDeg to maxDeg.
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = SsColors.hairline2;
    canvas.drawArc(rect, math.pi, math.pi, false, outer);

    // Major ticks at {10, 15, 20, 25, 30} — ink, 8 px long.
    final majorPaint = Paint()
      ..color = SsColors.ink
      ..strokeWidth = 1.5;
    for (final deg in const [10, 15, 20, 25, 30]) {
      _drawTick(canvas, center, radius, deg.toDouble(), 8, majorPaint);
    }

    // Minor ticks at the half-step intermediates — inkMuted, 5 px long.
    final minorPaint = Paint()
      ..color = SsColors.inkMuted
      ..strokeWidth = 1;
    for (final deg in const [7.5, 12.5, 17.5, 22.5, 27.5, 32.5]) {
      _drawTick(canvas, center, radius, deg, 5, minorPaint);
    }

    // Target marker — short thick steel-deep line at targetDeg.
    final targetPaint = Paint()
      ..color = SsColors.steelDeep
      ..strokeWidth = 3;
    _drawTick(canvas, center, radius, targetDeg, 12, targetPaint);

    // Needle — 3 px from center to perimeter at currentDeg.
    final needleAngle = _angleForDeg(currentDeg);
    final needleEnd = Offset(
      center.dx + radius * math.cos(needleAngle),
      center.dy - radius * math.sin(needleAngle),
    );
    final needlePaint = Paint()
      ..color = needleColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);

    // Hub — small filled circle anchoring the needle.
    canvas.drawCircle(
      center,
      4,
      Paint()..color = needleColor,
    );
  }

  void _drawTick(
    Canvas canvas,
    Offset center,
    double radius,
    double deg,
    double length,
    Paint paint,
  ) {
    final a = _angleForDeg(deg);
    final inner = Offset(
      center.dx + (radius - length) * math.cos(a),
      center.dy - (radius - length) * math.sin(a),
    );
    final outer = Offset(
      center.dx + radius * math.cos(a),
      center.dy - radius * math.sin(a),
    );
    canvas.drawLine(inner, outer, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcDialPainter oldDelegate) =>
      oldDelegate.currentDeg != currentDeg ||
      oldDelegate.targetDeg != targetDeg ||
      oldDelegate.toleranceDeg != toleranceDeg ||
      oldDelegate.minDeg != minDeg ||
      oldDelegate.maxDeg != maxDeg ||
      oldDelegate.needleColor != needleColor;
}
