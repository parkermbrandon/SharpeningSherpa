/// Tracks elapsed sharpening time across pause / resume cycles.
///
/// Pure value class — no `Stream`, no listeners. The screen is expected
/// to call [elapsed] from a frame ticker (or `ValueListenableBuilder`)
/// and rebuild the elapsed-time text accordingly.
///
/// `pause` is idempotent: calling it twice in a row is a no-op the second
/// time. Same for [resume] when not currently paused.
class SessionClock {
  SessionClock({required this.startedAt});

  final DateTime startedAt;
  final List<Duration> _pausedSegments = [];
  DateTime? _currentPauseStart;

  bool get isPaused => _currentPauseStart != null;

  void pause(DateTime now) {
    _currentPauseStart ??= now;
  }

  void resume(DateTime now) {
    final start = _currentPauseStart;
    if (start == null) return;
    _pausedSegments.add(now.difference(start));
    _currentPauseStart = null;
  }

  Duration elapsed(DateTime now) {
    final raw = now.difference(startedAt);
    final paused = _pausedSegments.fold<Duration>(
      Duration.zero,
      (acc, d) => acc + d,
    );
    final inPause = _currentPauseStart != null
        ? now.difference(_currentPauseStart!)
        : Duration.zero;
    return raw - paused - inPause;
  }
}
