import 'package:flutter/material.dart';

import '../tokens.dart';

/// Activity heatmap — 12 columns × 7 rows = 84 cells. Each cell is a
/// rounded square colored by its intensity tier (0 empty / 1 low / 2 mid
/// / 3 high). Cells are non-interactive in this turn.
///
/// Pass [intensities] in chronological order (oldest → today). Length is
/// expected to be 84; shorter lists pad the lead with zeros.
class SsHeatmap extends StatelessWidget {
  const SsHeatmap({super.key, required this.intensities});

  final List<int> intensities;

  static const int _cols = 12;
  static const int _rows = 7;
  static const int _expected = _cols * _rows;

  @override
  Widget build(BuildContext context) {
    final padded = intensities.length >= _expected
        ? intensities.sublist(intensities.length - _expected)
        : [
            ...List<int>.filled(_expected - intensities.length, 0),
            ...intensities,
          ];

    return LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.maxWidth.isFinite,
          'SsHeatmap must be placed in a context with a finite width '
          'constraint.',
        );
        const gap = 4.0;
        final cellSize = (constraints.maxWidth - gap * (_cols - 1)) / _cols;
        return SizedBox(
          height: cellSize * _rows + gap * (_rows - 1),
          child: Column(
            children: [
              for (var r = 0; r < _rows; r++) ...[
                if (r > 0) const SizedBox(height: gap),
                Row(
                  children: [
                    for (var c = 0; c < _cols; c++) ...[
                      if (c > 0) const SizedBox(width: gap),
                      _Cell(
                        size: cellSize,
                        intensity: padded[c * _rows + r],
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.size, required this.intensity});
  final double size;
  final int intensity;

  @override
  Widget build(BuildContext context) {
    final color = switch (intensity) {
      <= 0 => SsColors.hairline,
      1 => SsColors.signalGoodTint,
      2 => SsColors.goodTint40,
      _ => SsColors.signalGood,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
