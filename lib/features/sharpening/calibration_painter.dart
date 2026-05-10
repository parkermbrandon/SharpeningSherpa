import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/tokens.dart';

/// Crosshair / level dial drawn behind the Calibration animation.
///
/// Draws three concentric rings, eight angle ticks (every 45°), a center
/// "good zone" circle, and a moving dot. The outer ring style and dot
/// color flip when [steady] is true to mirror the design's "looking" vs
/// "locking" treatments.
class CalibrationPainter extends CustomPainter {
  CalibrationPainter({required this.dot, required this.steady});

  /// Current dot offset from the dial center in normalized coordinates.
  /// (0, 0) is center; magnitude 1.0 maps to ~55% of the dial radius
  /// (kept inside the mid ring so the dot stays visually within the
  /// "looking" zone).
  final Offset dot;

  /// True once the calibration animation enters its "steady" half.
  final bool steady;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = (size.shortestSide / 2) - 8;

    // Outer ring — dashed hairline when looking, solid green when steady.
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = steady ? 2 : 1.5
      ..color = steady ? SsColors.signalGood : SsColors.hairline2;
    if (steady) {
      canvas.drawCircle(center, maxR, outer);
    } else {
      _drawDashedCircle(canvas, center, maxR, outer);
    }

    // Mid + inner rings — always solid hairline.
    final midRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = SsColors.hairline;
    canvas.drawCircle(center, maxR * 0.66, midRing);
    canvas.drawCircle(center, maxR * 0.33, midRing);

    // Eight angle ticks at every 45°.
    final tickPaint = Paint()
      ..color = SsColors.hairline2
      ..strokeWidth = 1;
    for (var i = 0; i < 8; i++) {
      final theta = i * math.pi / 4;
      final inner = Offset(
        center.dx + (maxR - 6) * math.cos(theta),
        center.dy + (maxR - 6) * math.sin(theta),
      );
      final outerPt = Offset(
        center.dx + maxR * math.cos(theta),
        center.dy + maxR * math.sin(theta),
      );
      canvas.drawLine(inner, outerPt, tickPaint);
    }

    // Center good-zone.
    final goodZone = Paint()
      ..color = steady ? SsColors.goodTint22 : SsColors.ink05
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxR * 0.18, goodZone);

    // Moving dot.
    final dotPaint = Paint()
      ..color = steady ? SsColors.signalGood : SsColors.ink55
      ..style = PaintingStyle.fill;
    final dotPos = Offset(
      center.dx + dot.dx * maxR * 0.55,
      center.dy + dot.dy * maxR * 0.55,
    );
    canvas.drawCircle(dotPos, 8, dotPaint);
  }

  void _drawDashedCircle(
      Canvas canvas, Offset center, double radius, Paint paint) {
    const dashCount = 36;
    final step = 2 * math.pi / dashCount;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < dashCount; i += 2) {
      canvas.drawArc(rect, i * step, step, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CalibrationPainter oldDelegate) =>
      oldDelegate.dot != dot || oldDelegate.steady != steady;
}
