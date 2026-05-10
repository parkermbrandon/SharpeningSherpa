import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../tokens.dart';

/// Sparkline primitive used by Knife detail (in-band % over time) and
/// Summary (bevel angle over the just-completed session). Plots [series]
/// as a line; optionally overlays a horizontal green band defined by
/// [bandLow]/[bandHigh] (in series y-units) and brass dots at
/// [dotIndices].
///
/// The widget owns its [yMin]/[yMax] viewport — pass them when the
/// series doesn't naturally span 0–1 (Summary needs e.g. 12 ± 3 degrees).
/// When omitted, the viewport is `[0, 1]`.
class SsSparkline extends StatelessWidget {
  const SsSparkline({
    super.key,
    required this.series,
    this.height = 90,
    this.bandLow,
    this.bandHigh,
    this.dotIndices,
    this.yMin = 0,
    this.yMax = 1,
    this.lineColor = SsColors.steel,
    this.dotColor = SsColors.brass,
    this.bandColor = SsColors.goodTint22,
  });

  final List<double> series;
  final double height;
  final double? bandLow;
  final double? bandHigh;
  /// Indices to mark with brass dots. Pass `null` (default) to mark every
  /// point; pass `const []` to suppress all dots; pass specific indices
  /// to mark only those.
  final List<int>? dotIndices;
  final double yMin;
  final double yMax;
  final Color lineColor;
  final Color dotColor;
  final Color bandColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          series: series,
          bandLow: bandLow,
          bandHigh: bandHigh,
          dotIndices: dotIndices,
          yMin: yMin,
          yMax: yMax,
          lineColor: lineColor,
          dotColor: dotColor,
          bandColor: bandColor,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.series,
    required this.bandLow,
    required this.bandHigh,
    required this.dotIndices,
    required this.yMin,
    required this.yMax,
    required this.lineColor,
    required this.dotColor,
    required this.bandColor,
  });

  final List<double> series;
  final double? bandLow;
  final double? bandHigh;
  final List<int>? dotIndices;
  final double yMin;
  final double yMax;
  final Color lineColor;
  final Color dotColor;
  final Color bandColor;

  double _yPx(double v, Size size) {
    final t = ((v - yMin) / (yMax - yMin)).clamp(0.0, 1.0);
    return size.height - t * size.height;
  }

  double _xPx(int i, Size size) {
    if (series.length == 1) return size.width / 2;
    return (i / (series.length - 1)) * size.width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    if (bandLow != null && bandHigh != null) {
      final top = _yPx(bandHigh!, size);
      final bottom = _yPx(bandLow!, size);
      final rect = Rect.fromLTRB(0, top, size.width, bottom);
      canvas.drawRect(rect, Paint()..color = bandColor);
    }

    final stroke = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (var i = 0; i < series.length; i++) {
      final x = _xPx(i, size);
      final y = _yPx(series[i], size);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, stroke);

    final dot = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;
    final indices = dotIndices ??
        List<int>.generate(series.length, (i) => i);
    for (final i in indices) {
      if (i < 0 || i >= series.length) continue;
      canvas.drawCircle(Offset(_xPx(i, size), _yPx(series[i], size)), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      !listEquals(oldDelegate.series, series) ||
      oldDelegate.bandLow != bandLow ||
      oldDelegate.bandHigh != bandHigh ||
      !listEquals(oldDelegate.dotIndices, dotIndices) ||
      oldDelegate.yMin != yMin ||
      oldDelegate.yMax != yMax ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.dotColor != dotColor ||
      oldDelegate.bandColor != bandColor;
}
