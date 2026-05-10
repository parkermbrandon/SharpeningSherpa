import 'package:flutter/material.dart';

import '../tokens.dart';

enum SsKnifePhotoTone { regular, muted }

/// Diagonal-stripe placeholder standing in for a knife photograph.
/// Matches the `KnifePhoto` component in `design/ui.jsx`.
class SsKnifePhoto extends StatelessWidget {
  const SsKnifePhoto({
    super.key,
    this.label = 'PHOTO',
    this.height = 120,
    this.radius = SsRadius.lg2,
    this.tone = SsKnifePhotoTone.regular,
  });

  final String label;
  final double height;
  final double radius;
  final SsKnifePhotoTone tone;

  @override
  Widget build(BuildContext context) {
    final base = tone == SsKnifePhotoTone.muted
        ? SsColors.bgCanvas
        : SsColors.surfaceSunk;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _StripePainter(base: base),
          child: Stack(
            children: [
              Positioned(
                left: 10,
                bottom: 8,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: SsFontFamily.mono,
                    fontSize: SsFontSize.meta,
                    color: SsColors.ink42,
                    fontWeight: FontWeight.w500,
                    letterSpacing: SsTracking.absoluteFor(
                        SsTracking.kickerWide, SsFontSize.meta),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter({required this.base});
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = base;
    canvas.drawRect(Offset.zero & size, bg);

    final stripe = Paint()
      ..color = SsColors.ink05
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    const period = 14.0;
    final diag = size.width + size.height;
    for (double d = -size.height; d < diag; d += period) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), stripe);
    }
  }

  @override
  bool shouldRepaint(covariant _StripePainter oldDelegate) =>
      oldDelegate.base != base;
}
