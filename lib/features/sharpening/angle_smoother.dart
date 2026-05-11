/// One-pole exponential moving average for the live bevel-angle stream.
///
/// `update(raw)` returns the smoothed value and seeds itself on the first
/// call so there is no warm-up period visible to the user.
///
/// Pure value class — no Riverpod, no streams. Owned by the screen state
/// that consumes the angle stream.
class AngleSmoother {
  AngleSmoother({required this.alpha});

  /// EMA factor in [0, 1]. Higher = more responsive, less smoothing.
  final double alpha;

  double? _prev;

  /// Apply the EMA and return the smoothed sample. The first call seeds
  /// the filter with [raw] so callers don't see a transient drift.
  double update(double raw) {
    final prev = _prev;
    final next = prev == null ? raw : alpha * raw + (1 - alpha) * prev;
    _prev = next;
    return next;
  }
}
