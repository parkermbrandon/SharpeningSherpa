# Turn 4: Real Sharpen view — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the smoke-screen Sharpen view with the real live view — arc dial, glance bar, smoothed needle, band-status text, debounced haptics, keep-screen-awake, real elapsed timer, paused state, and a Claude-designed lost-connection treatment.

**Architecture:** Two new design-system painter components (`SsArcDial`, `SsGlanceBar`) layered into a rewritten `SharpenScreen` (`ConsumerStatefulWidget`) that holds session-local state — an `AngleSmoother` (one-pole EMA), a `SessionClock` (start/pause/resume value class), a 60 Hz `Ticker` (drives elapsed-time text + lost-connection gap detection), and Riverpod listeners on `angleStreamProvider` + `connectionStateProvider`. Smoothed value drives the visual; raw value drives band-status + haptics, per `design/translation-notes.md` § 09.

**Tech Stack:** Flutter, Riverpod 2.x, `wakelock_plus` (new dep), `package:flutter/services.dart` for `HapticFeedback`, `CustomPainter` for the dial, vanilla `AnimatedContainer` + `TweenAnimationBuilder<Color?>` for 120 ms color transitions.

**Source-of-truth references** (read these before starting; do not deviate from their explicit directives):
- `docs/turn-4-kickoff.md` — full requirements, non-goals, baked-in decisions
- `design/screens.md` § 09 — Sharpen layout
- `design/translation-notes.md` § "The live sharpening view (09)" — smoothing/transitions/keep-awake/haptics
- `design/flow.md` Journey 3 — End → Home (no Summary handoff this turn)
- `CLAUDE.md` — stack + conventions

**Project no-test policy applies.** Kickoff non-goal: "Do NOT add tests." This plan therefore has no TDD steps. Verification is `flutter analyze` after each Dart file is created or significantly modified, and `flutter build apk --debug` at the end.

---

## File map

### Create

| File | Responsibility |
|---|---|
| `lib/features/sharpening/sharpen_constants.dart` | Named constants (`kToleranceDeg`, `kEmaAlpha`, `kLostConnSampleGap`, `kHapticDebounce`, `kBandTransitionMs`). |
| `lib/features/sharpening/angle_smoother.dart` | `AngleSmoother` — one-pole EMA value class. |
| `lib/features/sharpening/session_clock.dart` | `SessionClock` — start/pause/resume value class returning elapsed `Duration`. |
| `lib/design_system/components/ss_arc_dial.dart` | `SsArcDial` widget + `SsDialState` enum + painter. Half-circle gauge, tolerance band, target marker, needle, numeric readout, status line. |
| `lib/design_system/components/ss_glance_bar.dart` | `SsGlanceBar` widget. Row of 21 `AnimatedContainer` bars; lit bar derived from `(currentDeg - targetDeg) / toleranceDeg`. |
| `docs/turn-reports/turn-4.md` | Stop report (final task). |

### Modify

| File | Why |
|---|---|
| `pubspec.yaml` | Add `wakelock_plus` dependency. |
| `lib/features/sharpening/sharpen_screen.dart` | Full rewrite — replaces the smoke screen. |

### Delete

*(none)*

---

## Build sequence rationale

1. Drop in the dependency first so subsequent code can `import 'package:wakelock_plus/wakelock_plus.dart'` without analyzer noise.
2. Constants → utilities (smoother, clock) → components (arc dial, glance bar) → screen rewrite.
   Each step depends only on the prior steps, so analyze runs cleanly along the way.
3. Verify with `flutter analyze` after each new file.
4. End-to-end `flutter build apk --debug` once the screen is fully wired.
5. Stop report.

---

## Task 1: Add `wakelock_plus` dependency

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Look up the latest stable `wakelock_plus` version**

Open https://pub.dev/packages/wakelock_plus in a browser (or `flutter pub add wakelock_plus --dry-run` if offline). Note the highest stable (non-pre-release) version — at time of writing the family is `^1.x`. **Pin the exact major.minor version you find** (e.g., `wakelock_plus: ^1.2.10`); record the chosen version for the stop report.

- [ ] **Step 2: Add the dependency to `pubspec.yaml`**

In the `dependencies:` block, after `flutter_blue_plus: ^2.3.2` and before `freezed_annotation:`, add:

```yaml
  wakelock_plus: ^<version-from-step-1>
```

Keep the alphabetical ordering of the existing block consistent (it currently reads roughly install-order, not alphabetical — match that pattern; place `wakelock_plus` near the other runtime-platform deps).

- [ ] **Step 3: Run `flutter pub get`**

Run: `flutter pub get`
Expected: `Got dependencies!` with no errors. A new `wakelock_plus` entry appears in `pubspec.lock`.

- [ ] **Step 4: Verify analyze is still clean**

Run: `flutter analyze`
Expected: Same three persistent `flutter_blue_plus:windows` warnings only. "No issues found!" otherwise.

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore(deps): add wakelock_plus for Sharpen keep-awake"
```

---

## Task 2: `sharpen_constants.dart`

**Files:**
- Create: `lib/features/sharpening/sharpen_constants.dart`

- [ ] **Step 1: Create the file**

```dart
/// Named constants for the live Sharpen view.
///
/// Pulled out of `sharpen_screen.dart` so the [SsArcDial] / [SsGlanceBar]
/// components can reach them without taking a dependency on the screen
/// file. Values track `design/translation-notes.md` § "The live
/// sharpening view (09)".
library;

/// Half-width of the in-band tolerance window, degrees.
///
/// TODO: wire to GATT Tolerance Band (0xf7a30004) when firmware lands.
/// Until then this is a single hardcoded constant — same placeholder
/// pattern as `_minutesPerGrit` in pre_session_screen.dart.
const double kToleranceDeg = 1.0;

/// One-pole EMA smoothing factor for the displayed angle.
/// `s = alpha * raw + (1 - alpha) * s_prev`. 0.3 per translation-notes § 09.
const double kEmaAlpha = 0.3;

/// Treat the connection as lost if no fresh angle sample arrives within
/// this gap. Catches silent stream stalls that don't surface as a BLE
/// disconnect event.
const Duration kLostConnSampleGap = Duration(seconds: 2);

/// Minimum spacing between band-crossing haptic pulses. Prevents a wobble
/// at the band boundary from rattling the user's hand.
const Duration kHapticDebounce = Duration(milliseconds: 500);

/// Color-transition duration on band changes — dial needle, status text,
/// glance-bar lit bar. Fast enough to feel responsive, slow enough not to
/// strobe at the boundary.
const int kBandTransitionMs = 120;
```

- [ ] **Step 2: Verify analyze is clean**

Run: `flutter analyze lib/features/sharpening/sharpen_constants.dart`
Expected: No issues.

---

## Task 3: `angle_smoother.dart`

**Files:**
- Create: `lib/features/sharpening/angle_smoother.dart`

- [ ] **Step 1: Create the file**

```dart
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
```

- [ ] **Step 2: Verify analyze is clean**

Run: `flutter analyze lib/features/sharpening/angle_smoother.dart`
Expected: No issues.

---

## Task 4: `session_clock.dart`

**Files:**
- Create: `lib/features/sharpening/session_clock.dart`

- [ ] **Step 1: Create the file**

```dart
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
```

- [ ] **Step 2: Verify analyze is clean**

Run: `flutter analyze lib/features/sharpening/session_clock.dart`
Expected: No issues.

- [ ] **Step 3: Commit the foundation**

```bash
git add lib/features/sharpening/sharpen_constants.dart \
        lib/features/sharpening/angle_smoother.dart \
        lib/features/sharpening/session_clock.dart
git commit -m "feat(sharpening): constants, EMA smoother, session clock"
```

---

## Task 5: `SsArcDial` component

**Files:**
- Create: `lib/design_system/components/ss_arc_dial.dart`

This is the largest single component. The painter draws the half-circle, ticks, tolerance band, target marker, and needle. The widget wraps the painter in a `GestureDetector` (for tap-to-pause), a `TweenAnimationBuilder<Color?>` (for the 120 ms needle/status-text color tween), and overlays the numeric readout + status line below the arc.

**Hit-test caveat (from kickoff):** The paused-state "Resume" button overlay and the lost-state banner are rendered **by the parent screen**, not inside this widget. Keep the painter pure.

- [ ] **Step 1: Create the file scaffold with the state enum and props**

```dart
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

  // ... build() comes in the next step
}
```

- [ ] **Step 2: Add the `build` method**

Append inside the class, replacing the trailing `// ... build() comes in the next step` comment:

```dart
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
```

- [ ] **Step 3: Add the `_Readout` widget**

Append below the `SsArcDial` class:

```dart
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
```

- [ ] **Step 4: Add the `_StatusLine` widget**

Append below `_Readout`:

```dart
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
```

- [ ] **Step 5: Add the `_ArcDialPainter`**

Append below `_StatusLine`:

```dart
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
    final bandPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, bandStart, bandEnd - bandStart, false)
      ..close();
    canvas.drawPath(
      bandPath,
      Paint()..color = SsColors.signalGood.withOpacity(0.12),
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
```

- [ ] **Step 6: Verify analyze is clean**

Run: `flutter analyze lib/design_system/components/ss_arc_dial.dart`
Expected: No issues. (If `withOpacity` triggers a deprecation warning on your Flutter version, swap to `Color.fromRGBO(94, 143, 102, 0.12)` — same color computed manually.)

- [ ] **Step 7: Commit**

```bash
git add lib/design_system/components/ss_arc_dial.dart
git commit -m "feat(design-system): SsArcDial — half-circle bevel gauge"
```

---

## Task 6: `SsGlanceBar` component

**Files:**
- Create: `lib/design_system/components/ss_glance_bar.dart`

- [ ] **Step 1: Create the file**

```dart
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
```

- [ ] **Step 2: Verify analyze is clean**

Run: `flutter analyze lib/design_system/components/ss_glance_bar.dart`
Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/design_system/components/ss_glance_bar.dart
git commit -m "feat(design-system): SsGlanceBar — peripheral-vision band indicator"
```

---

## Task 7: Rewrite `sharpen_screen.dart`

The existing file is 248 lines and is a smoke-screen placeholder. Replace it entirely. The new screen is a `ConsumerStatefulWidget` with a `SingleTickerProviderStateMixin` so it can hold session-local state (smoother, clock, paused/lost flags) and drive the elapsed-time text from a frame ticker.

**Files:**
- Modify: `lib/features/sharpening/sharpen_screen.dart` (full rewrite)

- [ ] **Step 1: Replace the file with the new implementation**

Overwrite `lib/features/sharpening/sharpen_screen.dart` with the following. The file is ~330 lines — provided in full because the rewrite is complete, not incremental.

```dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../design_system/components/ss_arc_dial.dart';
import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_glance_bar.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../knives/knife_repository.dart';
import 'angle_smoother.dart';
import 'grits.dart';
import 'session_clock.dart';
import 'sharpen_constants.dart';

/// Live Sharpen view. Renders the arc dial, glance bar, stats, and
/// action row, and owns the session-local state (smoother, clock,
/// paused / lost flags). End → Home; back → Pre-session (kept from
/// the smoke screen). The in-flight session holder + Summary handoff
/// land in turn 5.
class SharpenScreen extends ConsumerStatefulWidget {
  const SharpenScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  ConsumerState<SharpenScreen> createState() => _SharpenScreenState();
}

class _SharpenScreenState extends ConsumerState<SharpenScreen>
    with SingleTickerProviderStateMixin {
  late final AngleSmoother _smoother;
  late final SessionClock _clock;
  late final Ticker _ticker;

  ProviderSubscription<AsyncValue<double>>? _angleSub;
  ProviderSubscription<AsyncValue<BleConnectionState>>? _connSub;

  DateTime? _lastSampleAt;
  bool _isPaused = false;
  bool _isLost = false;
  double? _smoothedDeg;
  double? _rawDeg;
  bool? _inBand;
  DateTime? _lastHapticAt;

  // Drives elapsed-time text rebuilds (and the lost-conn gap check).
  // Bumped each ticker frame so the build closure observes a new value
  // and re-formats the elapsed Duration.
  int _tickFrame = 0;

  @override
  void initState() {
    super.initState();
    _smoother = AngleSmoother(alpha: kEmaAlpha);
    _clock = SessionClock(startedAt: DateTime.now());
    _ticker = createTicker(_onFrame)..start();
    WakelockPlus.enable();

    _angleSub = ref.listenManual<AsyncValue<double>>(
      angleStreamProvider,
      (prev, next) {
        final raw = next.valueOrNull;
        if (raw != null) _onAngle(raw);
      },
    );
    _connSub = ref.listenManual<AsyncValue<BleConnectionState>>(
      connectionStateProvider,
      (prev, next) {
        final state = next.valueOrNull;
        if (state == BleConnectionState.disconnected ||
            state == BleConnectionState.disconnecting) {
          _enterLost();
        }
      },
    );
  }

  @override
  void dispose() {
    _angleSub?.close();
    _connSub?.close();
    _ticker.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  void _onFrame(Duration _) {
    if (!mounted) return;
    final now = DateTime.now();
    final last = _lastSampleAt;
    if (last != null &&
        !_isLost &&
        now.difference(last) > kLostConnSampleGap) {
      _enterLost();
      return;
    }
    setState(() => _tickFrame++);
  }

  void _onAngle(double raw) {
    final now = DateTime.now();
    _lastSampleAt = now;

    if (_isLost) {
      // Auto-recovery: first fresh sample (or reconnect event) clears
      // lost state. Only resume the clock if the user wasn't separately
      // paused — pause and lost are independent sources.
      _isLost = false;
      if (!_isPaused) _clock.resume(now);
    }
    if (_isPaused) {
      // Frozen visuals: keep _smoothedDeg / _rawDeg at their last values
      // so the dial reads "frozen at last-known".
      setState(() {});
      return;
    }

    final smoothed = _smoother.update(raw);
    final target = _targetDeg();
    final nowInBand = (raw - target).abs() <= kToleranceDeg;
    final prevInBand = _inBand;
    final lastHaptic = _lastHapticAt;

    if (prevInBand != null &&
        nowInBand != prevInBand &&
        (lastHaptic == null ||
            now.difference(lastHaptic) > kHapticDebounce)) {
      HapticFeedback.mediumImpact();
      _lastHapticAt = now;
    }

    setState(() {
      _smoothedDeg = smoothed;
      _rawDeg = raw;
      _inBand = nowInBand;
    });
  }

  void _enterLost() {
    if (_isLost) return;
    final now = DateTime.now();
    setState(() {
      _isLost = true;
      // Pause the clock if the user wasn't already paused. SessionClock
      // doesn't model multiple pause sources, so symmetric guarding
      // here + in _onAngle keeps it consistent.
      if (!_isPaused) _clock.pause(now);
    });
  }

  void _togglePause() {
    if (_isLost) return; // Inert while lost — see kickoff §4.
    final now = DateTime.now();
    setState(() {
      if (_isPaused) {
        _isPaused = false;
        _clock.resume(now);
        WakelockPlus.enable();
      } else {
        _isPaused = true;
        _clock.pause(now);
        WakelockPlus.disable();
      }
    });
  }

  double _targetDeg() {
    final knives = ref.read(knivesProvider).valueOrNull;
    final knife = knives?.where((k) => k.id == widget.knifeId).firstOrNull;
    return knife?.targetAngle ?? 20.0;
  }

  SsDialState _dialState() {
    if (_isLost) return SsDialState.lost;
    if (_isPaused) return SsDialState.paused;
    final raw = _rawDeg;
    final target = _targetDeg();
    if (raw == null) return SsDialState.inBand; // pre-first-sample default
    if ((raw - target).abs() <= kToleranceDeg) return SsDialState.inBand;
    return raw > target ? SsDialState.tooSteep : SsDialState.tooShallow;
  }

  @override
  Widget build(BuildContext context) {
    final knivesAsync = ref.watch(knivesProvider);
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final knife = knivesAsync.valueOrNull
        ?.where((k) => k.id == widget.knifeId)
        .firstOrNull;
    final dotColor = connection == BleConnectionState.connected
        ? SsColors.signalGood
        : SsColors.signalBad;

    final target = _targetDeg();
    final smoothed = _smoothedDeg ?? target;
    final raw = _rawDeg ?? target;
    final state = _dialState();

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              knife?.name ?? 'Sharpening',
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${kGrits.first.label} · left side',
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onLongPress: kDebugMode ? _debugSimulateLost : null,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 28,
                alignment: Alignment.center,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
        child: Stack(
          children: [
            Column(
              children: [
                if (_isLost) const _LostConnBanner(),
                const SizedBox(height: 12),
                SsArcDial(
                  currentDeg: smoothed,
                  targetDeg: target,
                  toleranceDeg: kToleranceDeg,
                  rawDeg: raw,
                  state: state,
                  onTap: _isLost ? null : _togglePause,
                ),
                const SizedBox(height: 20),
                SsGlanceBar(
                  currentDeg: smoothed,
                  targetDeg: target,
                  toleranceDeg: kToleranceDeg,
                  state: state,
                ),
                const SizedBox(height: 20),
                _StatsRow(
                  target: target,
                  elapsed: _clock.elapsed(DateTime.now()),
                ),
                const Spacer(),
                _ActionRow(
                  isPaused: _isPaused,
                  isLost: _isLost,
                  onPauseResume: _togglePause,
                  onEnd: () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: 24),
              ],
            ),
            if (_isPaused && !_isLost)
              Positioned.fill(
                child: Center(child: _ResumeOverlay(onResume: _togglePause)),
              ),
          ],
        ),
      ),
    );
  }

  /// Debug-only: simulate a 3-second connection drop. Reachable only via
  /// long-press on the connection dot; gated by [kDebugMode] so it
  /// disappears in release builds.
  Future<void> _debugSimulateLost() async {
    final service = ref.read(bleServiceProvider);
    await service.disconnect();
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    await service.connect();
  }
}

class _LostConnBanner extends StatelessWidget {
  const _LostConnBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.parchment,
        borderRadius: BorderRadius.circular(SsRadius.md2),
        border: Border.all(color: SsColors.hairline2),
      ),
      child: Row(
        children: [
          const Icon(Icons.bluetooth_disabled,
              size: 18, color: SsColors.signalBad),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Connection lost',
                  style: TextStyle(
                    fontSize: SsFontSize.bodySm,
                    fontWeight: FontWeight.w600,
                    color: SsColors.signalBad,
                  ),
                ),
                Text(
                  'Trying to reconnect…',
                  style: TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const _PulseDots(),
        ],
      ),
    );
  }
}

class _PulseDots extends StatefulWidget {
  const _PulseDots();
  @override
  State<_PulseDots> createState() => _PulseDotsState();
}

class _PulseDotsState extends State<_PulseDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(2, (i) {
            final phase = (_c.value + i * 0.3) % 1.0;
            final opacity = (0.3 + 0.7 * (0.5 - (phase - 0.5).abs()) * 2)
                .clamp(0.3, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: SsColors.signalBad.withOpacity(opacity),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ResumeOverlay extends StatelessWidget {
  const _ResumeOverlay({required this.onResume});
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onResume,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: SsColors.ink.withOpacity(0.85),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Resume',
            style: TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.target, required this.elapsed});
  final double target;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final targetText = target.truncateToDouble() == target
        ? target.toStringAsFixed(0)
        : target.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(label: 'TARGET', value: '$targetText°'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'STROKES', value: '—'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(label: 'TIME', value: _format(elapsed)),
          ],
        ),
      ),
    );
  }

  static String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: SsFontSize.label,
              fontWeight: FontWeight.w600,
              color: SsColors.inkMuted,
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kicker, SsFontSize.label),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
              fontFamily: SsFontFamily.mono,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.isPaused,
    required this.isLost,
    required this.onPauseResume,
    required this.onEnd,
  });
  final bool isPaused;
  final bool isLost;
  final VoidCallback onPauseResume;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (!isLost) ...[
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SsColors.ink,
                foregroundColor: SsColors.parchment,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: onPauseResume,
              child: Text(isPaused ? 'Resume' : 'Pause'),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SsColors.parchment,
              foregroundColor: SsColors.signalBad,
              side: const BorderSide(color: SsColors.hairline2),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onEnd,
            child: const Text('End'),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Verify analyze is clean**

Run: `flutter analyze`
Expected: Same three persistent `flutter_blue_plus:windows` warnings only. "No issues found!" otherwise.
If you see a deprecation on `withOpacity` (Flutter ≥ 3.27 prefers `withValues(alpha: ...)`) — switch the two `.withOpacity(...)` callsites to `withValues(alpha: ...)`. The behavior is identical.

- [ ] **Step 3: Run a debug build to verify the screen compiles end-to-end**

Run: `flutter build apk --debug`
Expected: `✓ Built build\app\outputs\flutter-apk\app-debug.apk` in roughly 60 s.

- [ ] **Step 4: Commit the screen rewrite**

```bash
git add lib/features/sharpening/sharpen_screen.dart
git commit -m "feat(sharpening): real Sharpen view — arc dial, glance bar, smoothing, pause, lost-conn"
```

---

## Task 8: Manual smoke test (deferred to user)

The kickoff explicitly delegates the live-emulator test to the user. **Do not attempt to run `flutter run` from a non-interactive shell** — it requires a device/emulator and an interactive session.

- [ ] **Step 1: Document the smoke-test checklist**

Add the following block to the stop report (Task 9). The user will execute it themselves; you produce the checklist.

```
Smoke-test checklist (user runs on emulator or device):

  Home → Knives → tap a knife → "Sharpen this knife"
    → Pre-session screen renders ✅
  Pre-session "Begin calibration"
    → Calibration auto-advances after ~6 s ✅
  Sharpen screen
    → Arc dial visible ✅
    → Needle swings through the band every ~2 s ✅
    → Color flips green/red on band crossings ✅
    → Haptic pulse on each transition (debounced 500 ms) ✅
    → Glance-bar lit bar tracks the needle ✅
    → Time stat counts up in mm:ss ✅
    → Tap dial → paused state (dial freezes, "Resume" overlay,
      glance bar dims) ✅
    → Tap dial again or "Resume" button → live again ✅
    → Pause button toggles same as dial tap ✅
  Lost-connection (debug-only): long-press the connection dot in the
    AppBar
    → Banner appears, dial greys, Pause button hides ✅
    → After ~3 s reconnect: banner clears, dial resumes ✅
  End button → returns to Home ✅
  flutter analyze: clean (modulo the 3 BLE-Windows warnings) ✅
  flutter build apk --debug: succeeds ✅
```

---

## Task 9: Stop report

**Files:**
- Create: `docs/turn-reports/turn-4.md`

- [ ] **Step 1: Write the stop report**

Cover every bullet from the kickoff's "Stop & report" section. Include:

1. **File tree** — what was created (`sharpen_constants.dart`, `angle_smoother.dart`, `session_clock.dart`, `ss_arc_dial.dart`, `ss_glance_bar.dart`, `turn-4.md`), what was modified (`pubspec.yaml`, `pubspec.lock`, `sharpen_screen.dart`), what was deleted (none).
2. **Components extracted and usage count** — `SsArcDial` (1× in `sharpen_screen.dart`), `SsGlanceBar` (1× in `sharpen_screen.dart`).
3. **Exact `wakelock_plus` version pinned** — paste the version line from `pubspec.yaml`.
4. **Decisions made beyond the kickoff** — at minimum:
   - Minor-tick placement at the half-step intermediates (7.5/12.5/17.5/22.5/27.5/32.5°) — kickoff wording was ambiguous; this interpretation gives the cleanest visual.
   - `_tickFrame` int as a setState seed so the elapsed-time text rebuilds on every ticker frame — simpler than introducing a `ValueNotifier`.
   - `kDebugMode`-gated long-press on the connection dot triggers a 3 s `disconnect()` → `connect()` cycle, the least invasive way to surface the lost-conn treatment for verification.
   - Status-line text adds `'PAUSED'` and `'CONNECTION LOST'` strings — the kickoff specified the in-band/too-steep/too-shallow strings but left paused/lost copy implicit. Document the choice as Claude-designed and flag for design-team review.
5. **Deviations from the prompt** (none expected — flag any if they arise).
6. **Lost-connection treatment** — call out specifically as **"designed by Claude in turn 4, needs design-team review"**. Describe the visual: parchment banner with bluetooth-disabled icon, "Connection lost" + "Trying to reconnect…", animated 2-dot pulse; dial state goes to `lost` (needle + readout dim to `hairline2`); glance bar dims; Pause button hides; End button stays active; auto-recovers on first fresh sample or `connected` event.
7. **Recommended scope for turn 5** — verbatim per kickoff: in-flight session holder + Summary handoff + side/grit overlays + strokes-counter heuristic, plus opportunistic cleanups (e.g., remove the smoke-screen brass banner from the old `SharpenScreen` if any vestiges remain — none should after this turn).
8. **Concerns about painter performance / screen-level decisions** — at minimum:
   - `setState` on every 50 Hz angle sample triggers a full subtree rebuild; if jank is visible on emulator, the next iteration should extract the dial + glance bar behind a `ValueNotifier` so only those repaint per sample.
   - The 60 Hz ticker forces a full screen rebuild every frame purely so the elapsed-time text re-formats. A scoped `ValueListenableBuilder` over a `ValueNotifier<Duration>` would limit the rebuild radius if performance ends up mattering.
   - The pause/lost overlays are layered in a `Stack`; safe-area on the bottom action row uses no `SafeArea` wrapper yet — gesture-navigation phones may clip it slightly. Carry forward the same concern noted on Summary in turn 3.

- [ ] **Step 2: Commit the report**

```bash
git add docs/turn-reports/turn-4.md
git commit -m "docs: turn-4 stop report"
```

- [ ] **Step 3: Stop**

Per the kickoff's final paragraph: "Then stop. Do not begin the in-flight session holder, the Summary handoff, the side-switch overlay, the grit-change overlay, the strokes-counter heuristic, Onboarding, or Pairing." End the turn here.

---

## Non-goals (do not implement this turn)

Repeated verbatim from the kickoff so the engineer doesn't drift:

- No side-switch overlay (side stays hardcoded `"left"`).
- No grit-change overlay (grit stays hardcoded `kGrits.first.label`).
- No strokes-counter heuristic (`STROKES` cell stays `'—'`).
- No post-session Summary wiring (End → `/home`).
- No propagation of pre-session selections (target reads from `Knife.targetAngle`; tolerance reads from `kToleranceDeg`).
- No sensor-unavailable / can't-stabilize Calibration treatments.
- No voice coaching, Apple Health, share sheet, add-note modal.
- No tests.
- No drift persistence.
- No new dependencies beyond `wakelock_plus` without asking.
- No animation polish beyond the 120 ms band-color transition.
