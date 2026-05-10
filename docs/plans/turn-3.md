# Turn 3 — Session flow (without Sharpen depth) + History: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build out the sharpening session flow (Pre-session real, Calibration animated placeholder, Sharpen smoke screen, Summary read-only) plus a real History screen, deferring the live-Sharpen centerpiece (arc dial / glance bar / smoothing / haptics) to its own dedicated turn.

**Architecture:** Five screen replacements plus one cleanup pass. Pre-session and Summary read existing repository data through existing Riverpod providers; Calibration drives a `CustomPainter` from a local `Timer` (no BLE wiring this turn); the Sharpen stub watches `angleStreamProvider` for a single live number. Shared visuals are extracted into `Ss`-prefixed widgets after a second use emerges (`SsStepper`, `SsCheckRow`, `SsSparkline`, `SsHeatmap`). Date/duration formatters are lifted into `lib/features/history/session_format.dart` and shared across Home, Knife detail, History, and Summary. No new dependencies, no new repositories, no schema changes.

**Tech Stack:** Flutter (Dart) · `flutter_riverpod` 2.x · `go_router` 17.x · `freezed` 3.x · existing `SsColors`/`SsFontSize`/`SsSpacing`/`SsRadius`/`SsShadow`/`SsTracking`/`SsGradient` tokens · existing `SsCard`/`SsListCard`/`SsKnifePhoto`/`SsStatusPill`/`SsFilterChip`/`SsKicker`/`SsSectionHeader`/`SsErrorBanner` components.

---

## File structure

### Created

| Path | Responsibility |
|---|---|
| `lib/features/history/session_format.dart` | Pure helpers `relative(DateTime)` and `formatDur(Duration)`. Lifted from `home_screen.dart` and `knife_detail_screen.dart`. |
| `lib/features/history/session_grouping.dart` | Pure helper `groupSessionsByPeriod(List<Session>, {DateTime? now})` returning `List<({String heading, List<Session> sessions})>` with buckets "This week" / "Last week" / "{Month name}" or "{Month name} {year}" when year ≠ current. |
| `lib/features/sharpening/grits.dart` | Hardcoded 4-grit list: `Grit { id, label, sub, position }` for #400/#1000/#3000/#8000 with locked educational copy. Pure data; no provider. |
| `lib/features/sharpening/calibration_painter.dart` | `CustomPainter` for the crosshair/level dial — concentric rings, angle ticks, center good-zone, moving dot. Driven by a `progress` (0–1) and `dotOffset` parameter. |
| `lib/design_system/components/ss_stepper.dart` | Generic − / numeric / + stepper. Props: `value`, `min`, `max`, `step`, `onChanged`, `format` (lambda for display formatting). |
| `lib/design_system/components/ss_check_row.dart` | A row with a checkbox, label, optional sub-text, and an optional trailing widget. Tappable anywhere on the row. |
| `lib/design_system/components/ss_sparkline.dart` | `SsSparkline` widget: takes `series: List<double>`, optional `band: ({double low, double high})` for the green tolerance band, optional `dotIndices: List<int>` for brass dots. Replaces both the existing inline painter on Knife detail and the new one needed on Summary. |
| `lib/design_system/components/ss_heatmap.dart` | 12×7 activity grid. Takes `intensities: List<int>` (length 84) where each value is 0/1/2/3, plus `now: DateTime` for ordering. |
| `docs/turn-reports/turn-3.md` | Final stop-report (created in Task 8). |

### Modified

| Path | Change |
|---|---|
| `lib/features/sharpening/pre_session_screen.dart` | Full replacement (currently 18-line placeholder). |
| `lib/features/sharpening/calibration_screen.dart` | Full replacement (currently 31-line placeholder). Keep the existing `CalibrationMode` enum and constructor signature. |
| `lib/features/sharpening/sharpen_screen.dart` | Full replacement (currently 18-line placeholder). |
| `lib/features/sharpening/summary_screen.dart` | Full replacement (currently 18-line placeholder). |
| `lib/features/history/history_screen.dart` | Full replacement (currently 15-line placeholder). |
| `lib/features/knives/knives_fixtures.dart` | Synthesize `bevelSeries` (~100 samples around target with realistic noise) on at least 5 of the 10 sessions, and add non-null `gritBreakdown` to at least 3. Keep existing knife list and other session fields untouched. |
| `lib/features/home/home_screen.dart` | Replace local `_relative` and `_dur` private methods with imports from `session_format.dart`. Drop the duplicated definitions on `_SessionRow`. |
| `lib/features/knives/knife_detail_screen.dart` | Replace local `_relative` and `_dur` with imports from `session_format.dart`. Replace the inline `_SparklinePainter` + `CustomPaint` with `SsSparkline` (Task 6 lifts the painter into the new component). |

### Untouched (per non-goals)

`onboarding_screen.dart`, `pairing_screen.dart`, `app_router.dart`, `app_shell.dart`, `theme.dart`, `tokens.dart`, `main.dart`, `add_knife_screen.dart` (its existing stepper-like pattern stays — do NOT refactor turn-2 code mid-turn), `knives_screen.dart`, `settings_screen.dart`, `settings_state.dart`, all `services/ble/*` files, all `services/persistence/*` files, all `*.freezed.dart` generated files, all repository files.

### Routing

The router (`lib/routing/app_router.dart`) already has every route this turn needs:

- `/sharpening/:knifeId/pre-session` → `PreSessionScreen(knifeId: …)` (push, parentNav = root)
- `/sharpening/:knifeId/calibration` → `CalibrationScreen(mode: session, knifeId: …)` (push, parentNav = root)
- `/sharpening/:knifeId/sharpen` → `SharpenScreen(knifeId: …)` (push, parentNav = root)
- `/sessions/:sessionId` → `SummaryScreen(sessionId: …)` (push, parentNav = root)
- `/recalibrate` → `CalibrationScreen(mode: standalone)` (`fullscreenDialog: true` modal, parentNav = root)
- `/history` → `HistoryScreen()` (tab branch, lives inside the shell)

**No changes to `app_router.dart` in this turn.** The `Sharpen this knife` CTA on Knife detail and the Home hero card both currently snackbar; wire them to `context.push('/sharpening/${knife.id}/pre-session')` as part of Task 3 (Pre-session) so the flow is reachable end-to-end.

---

## Cross-cutting decisions (resolved before code)

These show up in multiple tasks. Locked here so per-task code is consistent.

| Decision | Choice | Rationale |
|---|---|---|
| **Sharpen scope this turn** | Single live numeric readout from `angleStreamProvider` (no smoothing), knife header + status dot + stat row placeholders + End button. **No** arc dial, glance bar, IN BAND status text, color transitions, haptics, keep-awake, Pause, lost-connection treatment, side-switch overlay, grit-change overlay, strokes counter heuristic, real elapsed timer. | Per kickoff: real Sharpen is its own dedicated turn. Smoke screen proves the BLE pipe end-to-end without doing the work that belongs there. |
| **Calibration timing** | Three states on a fixed 6-second `Timer.periodic` timeline: 0–3s "Looking for level" (dot wanders), 3–6s "Steady — locking baseline" (dot snaps to center, countdown 3-2-1 overlays), 6s done (auto-advance for `session` mode, pop for `standalone`). Drive the dot with a local `_t` value and `Math.sin` — NOT `angleStreamProvider`. | Per kickoff: real BLE-driven stable detection ships with the real Sharpen turn. |
| **Calibration → Sharpen transition** | `context.pushReplacement('/sharpening/$knifeId/sharpen')` so the user can't back-swipe into a finished calibration. | Per `design/flow.md` Journey 3: "08 Calibration should be *replaced* by 09 Sharpen on success." |
| **Sharpen End → Home transition** | `context.go(AppRoutes.home)` clears the entire session stack and re-roots at Home. | Per `design/flow.md` Journey 3 stack-management: "Done on Summary should pop to Home". The same applies to End from Sharpen since Summary isn't shipping its post-session mode this turn. |
| **Summary entry & exit** | Read-only mode only. Loaded by `sessionId` route param via `sessionRepositoryProvider.getAll()` filter (no new query method). "Done" → `context.pop()` so it returns to whichever screen pushed it (Home / Knife detail / History). | Per kickoff: live-flow Summary path defers to the real Sharpen turn. |
| **Pre-session selections cross-screen lifetime** | Screen-local `StatefulWidget` state. No provider, no repository, no carry-forward to Calibration / Sharpen. | Per kickoff: downstream screens don't consume them this turn. |
| **Grits source** | Hardcoded 4-grit list in `lib/features/sharpening/grits.dart` (#400 / #1000 / #3000 / #8000). No per-knife memory. Default: all four selected. | Per kickoff: per-knife default-grit selection is a future enhancement. |
| **Pre-session estimate copy** | `"$selectedCount stages selected · Est. ${selectedCount * 4} min"`. The "× 4 min" is a placeholder heuristic; flag in the report. | Per kickoff: explicit placeholder, called out as a guess. |
| **Pre-session target-angle range** | 8–30°, 0.5° step. Tick row highlights the closest of {10°, 15°, 20°, 25°, 30°}. Defaults to the knife's `targetAngle`. | Per `design/screens.md` § 07. The Add-knife screen's tighter 5–40 range is unchanged. |
| **History bucket headings** | "This week" (≥ start of current week, Mon-anchored), "Last week" (previous week), then `MMMM` for month boundaries this calendar year, then `MMMM yyyy` for older. | Per `design/screens.md` § 11. The year suffix is a defensive hedge for fixture sessions that cross New Year's. |
| **History heatmap window** | 84 cells = 12 columns × 7 rows. Earliest cell = today − 83 days. Each cell's intensity is the count of sessions on that calendar day, bucketed: 0 → empty, 1 → low, 2 → medium, ≥3 → high. Cells are non-interactive this turn. | Per `design/screens.md` § 11 and the "less ◯◯◯◯ more" legend. Three intensity tiers + empty matches the four-step legend. |
| **History filter chips** | Visible chips: All knives / This month / Personal bests / Western. Functional: All, This month, Personal bests. Western is visual-only with `// TODO: requires Knife.category enum field` comment. | Per kickoff: same pattern as Knives list (`_applyFilter` returns unfiltered for stub categories). |
| **Summary `bevelSeries` empty fallback** | When `Session.bevelSeries.isEmpty`, render a parchment `SsCard` containing the kicker `NO LIVE DATA CAPTURED` instead of the sparkline. Don't crash. | Older fixture sessions (older than Task 2's upgrade, or future read-only paths from drift) may have no series. |
| **Summary supportive sentence rotation** | Pick one of four variants based on data: `inBandFraction >= 0.85 && isPersonalBest` → "Your steadiest pass on this blade." · `inBandFraction >= 0.85` → "Tight, calm work — that's a clean edge." · `inBandFraction >= 0.70` → "Solid pass. The needle stayed honest." · else → "A little wobbly today — try slower strokes next time." | Per kickoff: small library keyed off the data; rotation documented. |
| **Component prefix** | `Ss` for shared widgets. | `design/translation-notes.md` and existing token classes. |
| **Imports** | Relative inside `lib/features/...` and `lib/design_system/...`. | Existing convention. |

---

## Task 1: Lift session formatters

**Files:**
- Create: `lib/features/history/session_format.dart`
- Modify: `lib/features/home/home_screen.dart`
- Modify: `lib/features/knives/knife_detail_screen.dart`

This task is pure refactoring — no behavior changes. It runs first because Tasks 5 (History grouping uses these helpers indirectly) and 6 (Summary header) need them too, and lifting once now prevents three implementations of the same code by Task 7.

- [ ] **Step 1.1: Create `session_format.dart`.**

Write `lib/features/history/session_format.dart`:

```dart
/// Date and duration formatters shared across Home, Knife detail, History,
/// and Summary session-row renderers. Pure functions — no provider, no
/// async, no formatting locale (Sharpening Sherpa is en-US only this
/// release).
library;

/// Relative-day phrase: "Today", "Yesterday", "N days ago", "N weeks ago".
/// Compares `when` (UTC) against `now ?? DateTime.now().toUtc()`. Returns a
/// stable bucket suitable for session-row meta lines.
String relative(DateTime when, {DateTime? now}) {
  final reference = (now ?? DateTime.now().toUtc());
  final diff = reference.difference(when);
  if (diff.inDays == 0) return 'Today';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  final weeks = (diff.inDays / 7).floor();
  return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
}

/// Duration formatter: `Nm SSs`, e.g. "11m 42s". Always two-digit seconds.
String formatDur(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '${m}m ${s.toString().padLeft(2, '0')}s';
}
```

- [ ] **Step 1.2: Replace `_relative` / `_dur` in `home_screen.dart`.**

Open `lib/features/home/home_screen.dart`. Add the import at the top with the other feature imports:

```dart
import '../history/session_format.dart';
```

Inside `_SessionRow.build`, change:

```dart
'${_relative(session.startedAt)} · ${session.strokes} strokes · ${_dur(session.duration)}',
```

to:

```dart
'${relative(session.startedAt)} · ${session.strokes} strokes · ${formatDur(session.duration)}',
```

Then delete the two private methods at the end of the `_SessionRow` class:

```dart
  String _relative(DateTime when) { ... }
  String _dur(Duration d) { ... }
```

- [ ] **Step 1.3: Replace `_relative` / `_dur` in `knife_detail_screen.dart`.**

Open `lib/features/knives/knife_detail_screen.dart`. Add the import:

```dart
import '../history/session_format.dart';
```

Inside the `_SessionRow.build`, change two callsites:

```dart
_relative(session.startedAt),
```
to
```dart
relative(session.startedAt),
```

and

```dart
'${session.strokes} strokes · ${_dur(session.duration)}',
```
to
```dart
'${session.strokes} strokes · ${formatDur(session.duration)}',
```

Delete the two private methods at the end of the `_SessionRow` class.

- [ ] **Step 1.4: Verify clean.**

Run: `flutter analyze`
Expected: No new issues. (Existing baseline issues, if any, are unchanged.)

- [ ] **Step 1.5: Commit.**

```bash
git add lib/features/history/session_format.dart lib/features/home/home_screen.dart lib/features/knives/knife_detail_screen.dart
git commit -m "refactor(history): lift relative/formatDur into shared session_format

Both home_screen and knife_detail had identical _relative/_dur
implementations. History (Task 5) and Summary (Task 6) need the
same helpers, so consolidate now."
```

---

## Task 2: Upgrade fixture sessions with `bevelSeries` and `gritBreakdown`

**Files:**
- Modify: `lib/features/knives/knives_fixtures.dart`

The Summary screen renders a bevel-vs-time sparkline against the tolerance band, plus a per-grit progress card. Both fields are nullable/empty on the existing fixtures. Synthesize realistic data on a subset so the Summary screen has something to render in dev — and the Knife detail edge-condition card stays interesting too.

- [ ] **Step 2.1: Add `dart:math` and a synthesizer at the top of the fixtures file.**

In `lib/features/knives/knives_fixtures.dart`, add at the top of the imports:

```dart
import 'dart:math';
```

After the `_defaultToleranceDeg` constant (around line 14), add:

```dart
/// Synthesize a ~100-sample bevel-angle series around [target] degrees.
/// Noise stddev ~ tolerance * 0.6, with a modest low-frequency wander so
/// the sparkline isn't flat. Deterministic per [seed] so rebuilds don't
/// reshuffle the visualization.
List<double> _synthBevelSeries({
  required double target,
  required double tolerance,
  required int seed,
  int samples = 100,
}) {
  final rng = Random(seed);
  final wanderAmp = tolerance * 0.4;
  final noiseStd = tolerance * 0.6;
  final wanderPeriod = samples / 2.5; // ~2 wanders across the session
  return List<double>.generate(samples, (i) {
    final wander = wanderAmp * sin((i / wanderPeriod) * 2 * pi);
    // Box-Muller-ish — average of three uniforms approximates normal.
    final n = (rng.nextDouble() + rng.nextDouble() + rng.nextDouble() - 1.5)
        * noiseStd;
    return target + wander + n;
  });
}
```

- [ ] **Step 2.2: Extend the `_session(...)` factory with optional series + grit fields.**

Replace the existing `_session(...)` function (around lines 243–273) with:

```dart
Session _session({
  required DateTime now,
  required String id,
  required String knifeId,
  required String knifeName,
  required int daysAgo,
  required Duration duration,
  required int strokes,
  required double inBand,
  required double avgDev,
  required double maxDev,
  required double target,
  bool isBest = false,
  List<double> bevelSeries = const [],
  List<GritBreakdown>? gritBreakdown,
}) {
  return Session(
    id: id,
    knifeId: knifeId,
    knifeName: knifeName,
    startedAt: now.subtract(Duration(days: daysAgo)),
    duration: duration,
    strokes: strokes,
    inBandFraction: inBand,
    avgDeviationDeg: avgDev,
    maxDeviationDeg: maxDev,
    isPersonalBest: isBest,
    targetAngleDeg: target,
    toleranceDeg: _defaultToleranceDeg,
    bevelSeries: bevelSeries,
    gritBreakdown: gritBreakdown,
    note: null,
  );
}
```

- [ ] **Step 2.3: Add `bevelSeries` to ≥5 sessions and `gritBreakdown` to ≥3 in `buildSessionFixtures()`.**

In `lib/features/knives/knives_fixtures.dart`, replace the body of `buildSessionFixtures()` so the following sessions get series and breakdowns. The id prefix `s-NNN` and other fields stay the same; just add the new arguments inline. Also: define a small helper for breakdowns inside the function:

```dart
List<Session> buildSessionFixtures() {
  final now = _now();

  GritBreakdown gb(String label, int strokes, double inBand) =>
      GritBreakdown(label: label, strokes: strokes, inBandFraction: inBand);

  return [
    _session(
      now: now,
      id: 's-001',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 4,
      duration: const Duration(minutes: 11, seconds: 42),
      strokes: 124,
      inBand: 0.92,
      avgDev: 0.42,
      maxDev: 1.85,
      target: 15.0,
      isBest: true,
      bevelSeries: _synthBevelSeries(
        target: 15.0, tolerance: _defaultToleranceDeg, seed: 1),
      gritBreakdown: [
        gb('#1000', 60, 0.94),
        gb('#3000', 40, 0.91),
        gb('#8000', 24, 0.88),
      ],
    ),
    _session(
      now: now,
      id: 's-002',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 8,
      duration: const Duration(minutes: 14, seconds: 3),
      strokes: 156,
      inBand: 0.87,
      avgDev: 0.55,
      maxDev: 2.10,
      target: 12.0,
      bevelSeries: _synthBevelSeries(
        target: 12.0, tolerance: _defaultToleranceDeg, seed: 2),
      gritBreakdown: [
        gb('#400', 50, 0.79),
        gb('#1000', 70, 0.91),
        gb('#3000', 36, 0.88),
      ],
    ),
    _session(
      now: now,
      id: 's-003',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 18,
      duration: const Duration(minutes: 16, seconds: 30),
      strokes: 198,
      inBand: 0.78,
      avgDev: 0.81,
      maxDev: 2.94,
      target: 16.0,
      bevelSeries: _synthBevelSeries(
        target: 16.0, tolerance: _defaultToleranceDeg, seed: 3),
      gritBreakdown: [
        gb('#1000', 90, 0.81),
        gb('#3000', 68, 0.78),
        gb('#8000', 40, 0.71),
      ],
    ),
    _session(
      now: now,
      id: 's-004',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 22,
      duration: const Duration(minutes: 9, seconds: 15),
      strokes: 102,
      inBand: 0.81,
      avgDev: 0.69,
      maxDev: 2.40,
      target: 15.0,
      bevelSeries: _synthBevelSeries(
        target: 15.0, tolerance: _defaultToleranceDeg, seed: 4),
    ),
    _session(
      now: now,
      id: 's-005',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 32,
      duration: const Duration(minutes: 19, seconds: 48),
      strokes: 240,
      inBand: 0.72,
      avgDev: 1.10,
      maxDev: 3.40,
      target: 20.0,
      bevelSeries: _synthBevelSeries(
        target: 20.0, tolerance: _defaultToleranceDeg, seed: 5),
    ),
    _session(
      now: now,
      id: 's-006',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 38,
      duration: const Duration(minutes: 13, seconds: 21),
      strokes: 168,
      inBand: 0.83,
      avgDev: 0.66,
      maxDev: 2.18,
      target: 16.0,
    ),
    _session(
      now: now,
      id: 's-007',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 41,
      duration: const Duration(minutes: 12, seconds: 5),
      strokes: 138,
      inBand: 0.89,
      avgDev: 0.50,
      maxDev: 1.95,
      target: 12.0,
    ),
    _session(
      now: now,
      id: 's-008',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 47,
      duration: const Duration(minutes: 10, seconds: 30),
      strokes: 116,
      inBand: 0.85,
      avgDev: 0.58,
      maxDev: 2.05,
      target: 15.0,
    ),
    _session(
      now: now,
      id: 's-009',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 53,
      duration: const Duration(minutes: 18, seconds: 12),
      strokes: 222,
      inBand: 0.69,
      avgDev: 1.22,
      maxDev: 3.65,
      target: 20.0,
    ),
    _session(
      now: now,
      id: 's-010',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 58,
      duration: const Duration(minutes: 15, seconds: 0),
      strokes: 184,
      inBand: 0.80,
      avgDev: 0.73,
      maxDev: 2.40,
      target: 16.0,
    ),
  ];
}
```

Now sessions s-001, s-002, s-003, s-004, s-005 have `bevelSeries` (5 sessions ≥ kickoff floor) and s-001, s-002, s-003 have `gritBreakdown` (3 sessions ≥ kickoff floor).

- [ ] **Step 2.4: Verify clean.**

Run: `flutter analyze`
Expected: No new issues. The `dart:math` import should be used.

- [ ] **Step 2.5: Commit.**

```bash
git add lib/features/knives/knives_fixtures.dart
git commit -m "test(fixtures): synthesize bevelSeries + gritBreakdown for Summary

Five of ten sessions now carry a deterministic ~100-sample
bevel-angle series around their target with realistic noise.
Three carry per-grit breakdowns. Both fields are read by the
Summary screen landing in Task 6."
```

---

## Task 3: Pre-session screen + grits + extracted components

**Files:**
- Create: `lib/features/sharpening/grits.dart`
- Create: `lib/design_system/components/ss_stepper.dart`
- Create: `lib/design_system/components/ss_check_row.dart`
- Modify: `lib/features/sharpening/pre_session_screen.dart`
- Modify: `lib/features/home/home_screen.dart` (wire the hero CTA)
- Modify: `lib/features/knives/knife_detail_screen.dart` (wire the "Sharpen this knife" CTA)

- [ ] **Step 3.1: Create `grits.dart`.**

Write `lib/features/sharpening/grits.dart`:

```dart
/// Sharpening grits available to a Pre-session run.
///
/// Hardcoded for this turn. Per-knife default-grit selection is a future
/// enhancement (no `Knife.preferredGrits` field today). Order matters:
/// the list reads coarse → fine, matching the position bar shown in the
/// Pre-session checklist.
class Grit {
  const Grit({
    required this.id,
    required this.label,
    required this.sub,
    required this.position,
  });

  final String id;
  final String label;
  final String sub;

  /// 0–1 position on the coarse-to-fine scale, drives the row's
  /// position-on-the-scale bar.
  final double position;
}

/// Source of truth for the four-grit ladder. Locked educational copy on
/// `sub` per `design/screens.md` § 07.
const List<Grit> kGrits = [
  Grit(id: '400',  label: '#400',  sub: 'Repair edge', position: 0.10),
  Grit(id: '1000', label: '#1000', sub: 'Set bevel',   position: 0.40),
  Grit(id: '3000', label: '#3000', sub: 'Refine',      position: 0.70),
  Grit(id: '8000', label: '#8000', sub: 'Polish',      position: 0.95),
];
```

- [ ] **Step 3.2: Create `SsStepper`.**

Write `lib/design_system/components/ss_stepper.dart`:

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

/// − / numeric / + stepper used by Pre-session for the target angle.
/// Generic over `double` values; pass [format] to control display
/// (e.g. trailing "°", padding, fixed decimals).
class SsStepper extends StatelessWidget {
  const SsStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.format,
  });

  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) {
    final canDec = value > min;
    final canInc = value < max;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: SsColors.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: Border.all(color: SsColors.hairline),
      ),
      child: Row(
        children: [
          _StepperButton(
            icon: Icons.remove,
            enabled: canDec,
            onTap: () => onChanged(
                (value - step).clamp(min, max)),
          ),
          Expanded(
            child: Center(
              child: Text(
                format(value),
                style: TextStyle(
                  fontSize: SsFontSize.numMd,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.numMd),
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: canInc,
            onTap: () => onChanged(
                (value + step).clamp(min, max)),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SsColors.surfaceSunk,
          borderRadius: BorderRadius.circular(SsRadius.md2),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? SsColors.ink : SsColors.inkSoft,
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.3: Create `SsCheckRow`.**

Write `lib/design_system/components/ss_check_row.dart`:

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

/// A row with a checkbox, label, optional sub-text, and an optional
/// trailing widget. Tappable anywhere in the row. Used by Pre-session
/// for the grit checklist; sized to drop into [SsListCard].
class SsCheckRow extends StatelessWidget {
  const SsCheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.sub,
    this.trailing,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: checked ? SsColors.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(SsRadius.tight),
                border: Border.all(
                  color: checked ? SsColors.ink : SsColors.hairline2,
                  width: 1.5,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check,
                      size: 16, color: SsColors.parchment)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: SsFontSize.body,
                      fontWeight: FontWeight.w600,
                      color: SsColors.ink,
                    ),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub!,
                      style: const TextStyle(
                        fontSize: SsFontSize.caption,
                        color: SsColors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.4: Replace `pre_session_screen.dart`.**

Write `lib/features/sharpening/pre_session_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_check_row.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/components/ss_stepper.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../home/suggested_knife.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';
import 'grits.dart';

const _angleMin = 8.0;
const _angleMax = 30.0;
const _angleStep = 0.5;
const _angleTicks = <double>[10, 15, 20, 25, 30];
const _minutesPerGrit = 4;

class PreSessionScreen extends ConsumerStatefulWidget {
  const PreSessionScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  ConsumerState<PreSessionScreen> createState() => _PreSessionScreenState();
}

class _PreSessionScreenState extends ConsumerState<PreSessionScreen> {
  double? _angle;
  Set<String> _selectedGritIds = kGrits.map((g) => g.id).toSet();

  @override
  Widget build(BuildContext context) {
    final knivesAsync = ref.watch(knivesProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('New session'),
      ),
      body: knivesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this knife.'),
        ),
        data: (knives) {
          final knife = knives.where((k) => k.id == widget.knifeId).firstOrNull;
          if (knife == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Knife not found.'),
            );
          }
          final angle = _angle ?? knife.targetAngle;
          return _Body(
            knife: knife,
            angle: angle,
            selectedGritIds: _selectedGritIds,
            onAngle: (v) => setState(() => _angle = v),
            onToggleGrit: (id) => setState(() {
              if (_selectedGritIds.contains(id)) {
                _selectedGritIds = {..._selectedGritIds}..remove(id);
              } else {
                _selectedGritIds = {..._selectedGritIds, id};
              }
            }),
            onBegin: () => context.push(
              '/sharpening/${widget.knifeId}/calibration',
            ),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.knife,
    required this.angle,
    required this.selectedGritIds,
    required this.onAngle,
    required this.onToggleGrit,
    required this.onBegin,
  });

  final Knife knife;
  final double angle;
  final Set<String> selectedGritIds;
  final ValueChanged<double> onAngle;
  final ValueChanged<String> onToggleGrit;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final canBegin = selectedGritIds.isNotEmpty;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 8, SsSpacing.s5_5, 120),
          children: [
            _KnifeCard(knife: knife),
            const SizedBox(height: 22),
            _AngleSection(knife: knife, angle: angle, onAngle: onAngle),
            const SizedBox(height: 22),
            _GritsSection(
              selectedIds: selectedGritIds,
              onToggle: onToggleGrit,
            ),
          ],
        ),
        Positioned(
          left: SsSpacing.s5_5,
          right: SsSpacing.s5_5,
          bottom: 16,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canBegin ? onBegin : null,
              child: const Text('Begin calibration'),
            ),
          ),
        ),
      ],
    );
  }
}

class _KnifeCard extends StatelessWidget {
  const _KnifeCard({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final overdue = (daysSinceSharpened(knife) ?? 0) >= 14;
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: SsKnifePhoto(
              height: 80,
              radius: SsRadius.md2,
              tone: knife.tone == KnifeTone.placeholder
                  ? SsKnifePhotoTone.muted
                  : SsKnifePhotoTone.regular,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  knife.name,
                  style: const TextStyle(
                    fontSize: SsFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                if (knife.subLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    knife.subLabel!,
                    style: const TextStyle(
                      fontSize: SsFontSize.caption,
                      color: SsColors.inkMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (overdue)
                      const SsStatusPill(
                          label: 'Touch-up', tone: SsPillTone.warn),
                    SsStatusPill(
                      label: '${knife.lifetimeStrokes} strokes',
                      tone: SsPillTone.neutral,
                      mono: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AngleSection extends StatelessWidget {
  const _AngleSection({
    required this.knife,
    required this.angle,
    required this.onAngle,
  });

  final Knife knife;
  final double angle;
  final ValueChanged<double> onAngle;

  @override
  Widget build(BuildContext context) {
    final hint = knife.type == null
        ? 'Recommended for this knife · ${_fmt(knife.targetAngle)}°'
        : 'Recommended for ${knife.type} · ${_fmt(knife.targetAngle)}°';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SsKicker('Target angle'),
        const SizedBox(height: 4),
        Text(
          hint,
          style: const TextStyle(
            fontSize: SsFontSize.caption,
            color: SsColors.inkMuted,
          ),
        ),
        const SizedBox(height: 12),
        SsStepper(
          value: angle,
          min: _angleMin,
          max: _angleMax,
          step: _angleStep,
          onChanged: onAngle,
          format: (v) => '${_fmt(v)}°',
        ),
        const SizedBox(height: 10),
        _TickRow(angle: angle, onTick: onAngle),
      ],
    );
  }

  static String _fmt(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _TickRow extends StatelessWidget {
  const _TickRow({required this.angle, required this.onTick});
  final double angle;
  final ValueChanged<double> onTick;

  @override
  Widget build(BuildContext context) {
    final closest = _closest(angle);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final t in _angleTicks)
          GestureDetector(
            onTap: () => onTick(t),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                '${t.toStringAsFixed(0)}°',
                style: TextStyle(
                  fontSize: SsFontSize.bodySm,
                  fontWeight: t == closest ? FontWeight.w700 : FontWeight.w500,
                  color: t == closest ? SsColors.ink : SsColors.inkMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }

  double _closest(double a) {
    double best = _angleTicks.first;
    double bestDiff = (a - best).abs();
    for (final t in _angleTicks) {
      final d = (a - t).abs();
      if (d < bestDiff) {
        best = t;
        bestDiff = d;
      }
    }
    return best;
  }
}

class _GritsSection extends StatelessWidget {
  const _GritsSection({required this.selectedIds, required this.onToggle});
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final count = selectedIds.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SsKicker('Grit progression'),
        const SizedBox(height: 8),
        SsListCard(
          children: [
            for (final g in kGrits)
              SsCheckRow(
                label: g.label,
                sub: g.sub,
                checked: selectedIds.contains(g.id),
                onChanged: (_) => onToggle(g.id),
                trailing: _PositionBar(position: g.position),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '$count ${count == 1 ? "stage" : "stages"} selected · '
            'Est. ${count * _minutesPerGrit} min',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _PositionBar extends StatelessWidget {
  const _PositionBar({required this.position});
  final double position;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 6,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: SsColors.hairline,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          FractionallySizedBox(
            widthFactor: position,
            child: Container(
              decoration: BoxDecoration(
                color: SsColors.steelDeep,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3.5: Wire the Home hero card CTA.**

In `lib/features/home/home_screen.dart`, find the `_SuggestedHeroCard` widget. Inside its `ElevatedButton.icon`, replace the `onPressed` body:

```dart
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sharpening flow — coming soon')),
                );
              },
```

with:

```dart
              onPressed: () => context.push(
                '/sharpening/${knife.id}/pre-session',
              ),
```

(`knife` is already in scope on the widget.)

- [ ] **Step 3.6: Wire the Knife detail "Sharpen this knife" CTA.**

In `lib/features/knives/knife_detail_screen.dart`, find the trailing `ElevatedButton` in `_Body.build` (around lines 154–162). Replace the `onPressed`:

```dart
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sharpening flow — coming soon')),
            ),
```

with:

```dart
            onPressed: () => context.push(
              '/sharpening/${knife.id}/pre-session',
            ),
```

(`knife` is in scope on the widget.)

- [ ] **Step 3.7: Verify clean.**

Run: `flutter analyze`
Expected: No new issues.

- [ ] **Step 3.8: Smoke-check Pre-session manually (if emulator available).**

Run: `flutter run -d <android-emulator-id>`
Tap Knife detail → Sharpen this knife → confirm Pre-session loads with the knife's target angle defaulted in the stepper, all four grits checked, `4 stages selected · Est. 16 min` footer copy, and the "Begin calibration" CTA enabled. Toggle off all four grits → confirm CTA disables. Tap a tick (e.g., `25°`) → confirm the stepper jumps. Skippable if no emulator handy; documented as a turn-9 verification deferral pattern.

- [ ] **Step 3.9: Commit.**

```bash
git add lib/features/sharpening/grits.dart lib/features/sharpening/pre_session_screen.dart lib/design_system/components/ss_stepper.dart lib/design_system/components/ss_check_row.dart lib/features/home/home_screen.dart lib/features/knives/knife_detail_screen.dart
git commit -m "feat(sharpening): pre-session screen + SsStepper/SsCheckRow

Real implementation of design/screens.md § 07. Knife card,
target-angle stepper (8-30°, 0.5° step, 5 tick presets), 4-grit
progression checklist with locked educational copy, footer
estimate, CTA disabled when zero grits. Selections are
screen-local; downstream Sharpen turn handles cross-screen
session config. Wires Home hero + Knife detail CTAs into the
flow."
```

---

## Task 4: Calibration screen + painter

**Files:**
- Create: `lib/features/sharpening/calibration_painter.dart`
- Modify: `lib/features/sharpening/calibration_screen.dart`

- [ ] **Step 4.1: Create `calibration_painter.dart`.**

Write `lib/features/sharpening/calibration_painter.dart`:

```dart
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

  /// Current dot offset from the dial center in normalized coordinates
  /// where (0, 0) is center and the unit circle aligns with the
  /// outermost ring.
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
```

- [ ] **Step 4.2: Replace `calibration_screen.dart`.**

Write `lib/features/sharpening/calibration_screen.dart`:

```dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import 'calibration_painter.dart';

/// Whether calibration was launched from inside a session or as a
/// standalone flow from Settings → Recalibrate device. The flow guidance
/// in `design/flow.md` § Journey 5 makes this distinction load-bearing
/// for the post-stable transition.
enum CalibrationMode { session, standalone }

const _wanderSeconds = 3.0;
const _steadySeconds = 3.0;
const _totalSeconds = _wanderSeconds + _steadySeconds;
const _frameRate = 30; // Hz — Timer.periodic at ~33ms.

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({
    super.key,
    required this.mode,
    this.knifeId,
  });

  final CalibrationMode mode;
  final String? knifeId;

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  Timer? _ticker;
  double _elapsed = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 1000 ~/ _frameRate),
      _tick,
    );
  }

  void _tick(Timer t) {
    if (!mounted) return;
    setState(() => _elapsed += 1 / _frameRate);
    if (_elapsed >= _totalSeconds && !_completed) {
      _completed = true;
      _ticker?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.mode == CalibrationMode.session && widget.knifeId != null) {
          context.pushReplacement(
              '/sharpening/${widget.knifeId}/sharpen');
        } else {
          context.pop();
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steady = _elapsed >= _wanderSeconds;
    final dot = _dotForElapsed(_elapsed);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('● Calibrate'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Lay the blade flat',
              style: TextStyle(
                fontSize: SsFontSize.h2,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Hold the knife flat against the stone with the clip facing up. '
              'We\'ll lock the baseline as soon as it settles.',
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size.infinite,
                        painter: CalibrationPainter(
                          dot: dot,
                          steady: steady,
                        ),
                      ),
                      if (steady) _Countdown(elapsed: _elapsed),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _StatusCard(steady: steady),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Watch the 30-second guide',
                style: TextStyle(
                  fontSize: SsFontSize.bodySm,
                  color: SsColors.steelDeep,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Wandering dot in the outer band for the first 3s, snapping to a tight
  /// jitter near center for the next 3s.
  Offset _dotForElapsed(double t) {
    if (t < _wanderSeconds) {
      final phase = t * 1.4;
      final r = 0.85 + 0.10 * math.sin(t * 0.9);
      return Offset(r * math.cos(phase * 2 * math.pi),
          r * math.sin(phase * 2 * math.pi * 0.6));
    }
    // Steady: small jitter around center.
    final tt = t - _wanderSeconds;
    final jitter = 0.08;
    return Offset(jitter * math.sin(tt * 6), jitter * math.cos(tt * 7));
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.elapsed});
  final double elapsed;

  @override
  Widget build(BuildContext context) {
    final remaining = (_totalSeconds - elapsed).ceil().clamp(0, 3);
    return Text(
      '$remaining',
      style: const TextStyle(
        fontSize: SsFontSize.displayLg,
        fontWeight: FontWeight.w600,
        color: SsColors.signalGood,
        fontFamily: SsFontFamily.mono,
        height: 1.0,
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.steady});
  final bool steady;

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: steady ? SsColors.signalGood : SsColors.ink55,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              steady ? 'Steady — locking baseline' : 'Looking for level',
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4.3: Verify clean.**

Run: `flutter analyze`
Expected: No new issues.

- [ ] **Step 4.4: Commit.**

```bash
git add lib/features/sharpening/calibration_painter.dart lib/features/sharpening/calibration_screen.dart
git commit -m "feat(sharpening): calibration screen + crosshair painter

Animated placeholder per kickoff — local Timer drives a 6s
timeline (3s 'looking for level', 3s 'steady' with countdown,
auto-advance). No BLE wiring. Session mode pushReplaces into
Sharpen; standalone mode pops back to Settings."
```

---

## Task 5: Sharpen smoke screen

**Files:**
- Modify: `lib/features/sharpening/sharpen_screen.dart`

- [ ] **Step 5.1: Replace `sharpen_screen.dart`.**

Write `lib/features/sharpening/sharpen_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../knives/knife_repository.dart';
import 'grits.dart';

/// Minimal "smoke screen" Sharpen view per the turn-3 kickoff. Wires
/// `angleStreamProvider` to a single live readout to prove the BLE pipe
/// works end-to-end. The real arc dial / glance bar / smoothing /
/// haptics / keep-awake / band-status / pause / lost-connection
/// treatment ships in its own dedicated turn.
class SharpenScreen extends ConsumerWidget {
  const SharpenScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final dotColor = connection == BleConnectionState.connected
        ? SsColors.signalGood
        : SsColors.signalBad;

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: knivesAsync.when(
          loading: () => const SsKicker('Sharpening'),
          error: (_, _) => const SsKicker('Sharpening'),
          data: (knives) {
            final knife = knives.where((k) => k.id == knifeId).firstOrNull;
            return Column(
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
            );
          },
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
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
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
        child: Column(
          children: [
            const SizedBox(height: 12),
            const SsErrorBanner(
              message:
                  'Smoke-screen Sharpen — full live view ships in a later turn.',
            ),
            const SizedBox(height: 32),
            const Expanded(
              child: Center(child: _LiveAngle()),
            ),
            knivesAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (knives) {
                final knife = knives
                    .where((k) => k.id == knifeId)
                    .firstOrNull;
                return _StatsRow(target: knife?.targetAngle);
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SsColors.parchment,
                  foregroundColor: SsColors.signalBad,
                  side: const BorderSide(color: SsColors.hairline2),
                  elevation: 0,
                ),
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('End'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _LiveAngle extends ConsumerWidget {
  const _LiveAngle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final angleAsync = ref.watch(angleStreamProvider);
    final value = angleAsync.valueOrNull;
    final text = value == null ? '—' : value.toStringAsFixed(1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SsKicker('Live bevel'),
        const SizedBox(height: 12),
        Row(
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
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.target});
  final double? target;

  @override
  Widget build(BuildContext context) {
    final targetText = target == null
        ? '—'
        : target!.truncateToDouble() == target
            ? target!.toStringAsFixed(0)
            : target!.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(label: 'TARGET', value: '$targetText°'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'STROKES', value: '—'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'TIME', value: '00:00'),
          ],
        ),
      ),
    );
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
              letterSpacing:
                  SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.label),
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
```

- [ ] **Step 5.2: Verify clean.**

Run: `flutter analyze`
Expected: No new issues.

- [ ] **Step 5.3: Commit.**

```bash
git add lib/features/sharpening/sharpen_screen.dart
git commit -m "feat(sharpening): smoke-screen Sharpen with live angle readout

Single live numeric from angleStreamProvider — proves the BLE
pipe works end-to-end without doing the work that belongs in
the dedicated Sharpen turn (arc dial, glance bar, smoothing,
haptics, keep-awake, paused/lost-connection states). Banner
makes the placeholder nature explicit. End → context.go(home)
clears the entire session stack per design/flow.md."
```

---

## Task 6: Summary screen + SsSparkline + Knife detail migration

**Files:**
- Create: `lib/design_system/components/ss_sparkline.dart`
- Modify: `lib/features/sharpening/summary_screen.dart`
- Modify: `lib/features/knives/knife_detail_screen.dart` (migrate to `SsSparkline`)

- [ ] **Step 6.1: Create `SsSparkline`.**

Write `lib/design_system/components/ss_sparkline.dart`:

```dart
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
    this.dotIndices = const [],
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
  final List<int> dotIndices;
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
  final List<int> dotIndices;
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

    final dot = Paint()..color = dotColor..style = PaintingStyle.fill;
    final indices = dotIndices.isNotEmpty
        ? dotIndices
        : List<int>.generate(series.length, (i) => i);
    for (final i in indices) {
      if (i < 0 || i >= series.length) continue;
      canvas.drawCircle(Offset(_xPx(i, size), _yPx(series[i], size)), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.bandLow != bandLow ||
      oldDelegate.bandHigh != bandHigh ||
      oldDelegate.dotIndices != dotIndices ||
      oldDelegate.yMin != yMin ||
      oldDelegate.yMax != yMax;
}
```

- [ ] **Step 6.2: Migrate Knife detail's inline painter to `SsSparkline`.**

In `lib/features/knives/knife_detail_screen.dart`:

1. Add the import:

```dart
import '../../design_system/components/ss_sparkline.dart';
```

2. In `_EdgeConditionCard.build`, replace the `SizedBox(height: 90, width: double.infinity, child: CustomPaint(painter: _SparklinePainter(series: series)))` with:

```dart
          SsSparkline(
            series: series,
            // Knife detail plots in-band fraction in [0, 1].
          ),
```

3. Delete the `_SparklinePainter` class at the bottom of the file (lines ~318–358).

- [ ] **Step 6.3: Replace `summary_screen.dart`.**

Write `lib/features/sharpening/summary_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_sparkline.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../history/history_models.dart';
import '../history/session_format.dart';
import '../history/session_repository.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';

/// Read-only Summary screen. The post-session "just completed" mode
/// (with cleared back stack and "Done → Home") ships with the dedicated
/// Sharpen turn; today this only renders existing fixture sessions
/// reached from Home / Knife detail / History session-row taps.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsProvider);
    final knivesAsync = ref.watch(knivesProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('Session complete'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share — coming soon')),
            ),
          ),
        ],
      ),
      body: sessionsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this session.'),
        ),
        data: (sessions) {
          final session =
              sessions.where((s) => s.id == sessionId).firstOrNull;
          if (session == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Session not found.'),
            );
          }
          final knife = knivesAsync.valueOrNull
              ?.where((k) => k.id == session.knifeId)
              .firstOrNull;
          return _Body(session: session, knife: knife);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.session, required this.knife});
  final Session session;
  final Knife? knife;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 8, SsSpacing.s5_5, 120),
          children: [
            _KnifeHeader(session: session, knife: knife),
            const SizedBox(height: 18),
            _HeroScoreCard(session: session),
            const SizedBox(height: 18),
            _StatsGrid(session: session),
            if (session.gritBreakdown != null) ...[
              const SizedBox(height: 18),
              const SsKicker('By grit'),
              const SizedBox(height: 8),
              _ByGritCard(breakdowns: session.gritBreakdown!),
            ],
          ],
        ),
        Positioned(
          left: SsSpacing.s5_5,
          right: SsSpacing.s5_5,
          bottom: 16,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add note — coming soon')),
                  ),
                  child: const Text('Add note'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KnifeHeader extends StatelessWidget {
  const _KnifeHeader({required this.session, required this.knife});
  final Session session;
  final Knife? knife;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _timeOfDay(session.startedAt);
    final dateLabel = relative(session.startedAt);
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: SsKnifePhoto(
            height: 56,
            radius: SsRadius.md2,
            tone: knife?.tone == KnifeTone.placeholder
                ? SsKnifePhotoTone.muted
                : SsKnifePhotoTone.regular,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.knifeName,
                style: const TextStyle(
                  fontSize: SsFontSize.bodyLg,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$dateLabel · $timeLabel · ${formatDur(session.duration)}',
                style: const TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// "7:42 AM" formatting without intl. The fixture sessions are UTC
  /// timestamps; render the time-of-day component directly.
  String _timeOfDay(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$mm $ampm';
  }
}

class _HeroScoreCard extends StatelessWidget {
  const _HeroScoreCard({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final pct = (session.inBandFraction * 100).round();
    final supportive = _supportiveLine(session);
    final hasSeries = session.bevelSeries.isNotEmpty;
    final low = session.targetAngleDeg - session.toleranceDeg;
    final high = session.targetAngleDeg + session.toleranceDeg;
    // Pad the y viewport by 1.5× tolerance on each side so the band
    // doesn't crowd the top/bottom edges.
    final yMin = session.targetAngleDeg - session.toleranceDeg * 2.5;
    final yMax = session.targetAngleDeg + session.toleranceDeg * 2.5;

    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      radius: SsRadius.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SsKicker('In band'),
              const Spacer(),
              if (session.isPersonalBest)
                const SsStatusPill(label: 'Personal best', tone: SsPillTone.brass),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct',
                style: TextStyle(
                  fontSize: SsFontSize.numLg,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.numLg),
                  height: 1.0,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Text(
                  '%',
                  style: TextStyle(
                    fontSize: SsFontSize.h2,
                    color: SsColors.inkMuted,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            supportive,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.ink2,
            ),
          ),
          const SizedBox(height: 14),
          if (hasSeries)
            SsSparkline(
              series: session.bevelSeries,
              bandLow: low,
              bandHigh: high,
              yMin: yMin,
              yMax: yMax,
              lineColor: SsColors.steelDeep,
              // Sparkline-of-many doesn't need brass dots at every sample.
              dotIndices: const [],
            )
          else
            Container(
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SsColors.surfaceSunk,
                borderRadius: BorderRadius.circular(SsRadius.md2),
              ),
              child: const SsKicker('No live data captured'),
            ),
        ],
      ),
    );
  }

  String _supportiveLine(Session s) {
    if (s.inBandFraction >= 0.85 && s.isPersonalBest) {
      return 'Your steadiest pass on this blade.';
    }
    if (s.inBandFraction >= 0.85) {
      return 'Tight, calm work — that\'s a clean edge.';
    }
    if (s.inBandFraction >= 0.70) {
      return 'Solid pass. The needle stayed honest.';
    }
    return 'A little wobbly today — try slower strokes next time.';
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(
              label: 'STROKES',
              value: session.strokes.toString(),
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(
              label: 'AVG DEV',
              value: '${session.avgDeviationDeg.toStringAsFixed(2)}°',
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(
              label: 'MAX DEV',
              value: '${session.maxDeviationDeg.toStringAsFixed(2)}°',
            ),
          ],
        ),
      ),
    );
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
              letterSpacing:
                  SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.label),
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

class _ByGritCard extends StatelessWidget {
  const _ByGritCard({required this.breakdowns});
  final List<GritBreakdown> breakdowns;

  @override
  Widget build(BuildContext context) {
    return SsListCard(
      children: [
        for (final b in breakdowns) _ByGritRow(breakdown: b),
      ],
    );
  }
}

class _ByGritRow extends StatelessWidget {
  const _ByGritRow({required this.breakdown});
  final GritBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final pct = (breakdown.inBandFraction * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              breakdown.label,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
                fontFamily: SsFontFamily.mono,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: breakdown.inBandFraction,
                minHeight: 6,
                color: SsColors.steelDeep,
                backgroundColor: SsColors.hairline,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${breakdown.strokes}',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
              fontFamily: SsFontFamily.mono,
            ),
          ),
          const SizedBox(width: 8),
          SsStatusPill(label: '$pct%', tone: SsPillTone.neutral, mono: true),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6.4: Verify clean.**

Run: `flutter analyze`
Expected: No new issues. The deletion of `_SparklinePainter` from `knife_detail_screen.dart` should not leave any unused imports.

- [ ] **Step 6.5: Smoke-check Summary manually (if emulator available).**

Run the app and tap a session row on Home → Summary opens with hero score, sparkline (band visible if session has `bevelSeries`), stats grid, and "By grit" card (only if `gritBreakdown` is non-null). The "Done" button pops back to Home. Repeat from Knife detail to confirm the entry point is preserved. Skippable if no emulator.

- [ ] **Step 6.6: Commit.**

```bash
git add lib/design_system/components/ss_sparkline.dart lib/features/sharpening/summary_screen.dart lib/features/knives/knife_detail_screen.dart
git commit -m "feat(sharpening): summary screen + SsSparkline

Read-only Summary per design/screens.md § 10. Hero score with
bevel-vs-time sparkline + tolerance band, stats grid, optional
'By grit' card. Knife detail's hand-rolled sparkline migrates
to the new shared SsSparkline component."
```

---

## Task 7: History screen + heatmap + grouping

**Files:**
- Create: `lib/features/history/session_grouping.dart`
- Create: `lib/design_system/components/ss_heatmap.dart`
- Modify: `lib/features/history/history_screen.dart`

- [ ] **Step 7.1: Create `session_grouping.dart`.**

Write `lib/features/history/session_grouping.dart`:

```dart
import 'history_models.dart';

/// A grouped bucket of sessions for the History screen.
class SessionBucket {
  const SessionBucket({required this.heading, required this.sessions});
  final String heading;
  final List<Session> sessions;
}

/// Bucket [sessions] (newest first, as the repository emits them) into
/// readable date headings. Buckets:
/// - "This week" — sessions in the current week (Mon-anchored)
/// - "Last week" — sessions in the previous week
/// - "{Month name}" — older sessions, this calendar year
/// - "{Month name} {year}" — older sessions, prior years
///
/// Empty buckets are dropped from the result.
List<SessionBucket> groupSessionsByPeriod(
  List<Session> sessions, {
  DateTime? now,
}) {
  if (sessions.isEmpty) return const [];
  final reference = (now ?? DateTime.now().toUtc());
  final today = DateTime.utc(reference.year, reference.month, reference.day);

  // Monday-anchored start of the current week.
  final daysSinceMonday = today.weekday - DateTime.monday;
  final thisWeekStart = today.subtract(Duration(days: daysSinceMonday));
  final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));

  final buckets = <String, List<Session>>{};
  final order = <String>[];

  void put(String heading, Session s) {
    if (!buckets.containsKey(heading)) {
      buckets[heading] = [];
      order.add(heading);
    }
    buckets[heading]!.add(s);
  }

  for (final s in sessions) {
    final day = DateTime.utc(
        s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (!day.isBefore(thisWeekStart)) {
      put('This week', s);
    } else if (!day.isBefore(lastWeekStart)) {
      put('Last week', s);
    } else if (day.year == reference.year) {
      put(_monthName(day.month), s);
    } else {
      put('${_monthName(day.month)} ${day.year}', s);
    }
  }

  return [for (final h in order) SessionBucket(heading: h, sessions: buckets[h]!)];
}

String _monthName(int m) => const [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ][m - 1];
```

- [ ] **Step 7.2: Create `SsHeatmap`.**

Write `lib/design_system/components/ss_heatmap.dart`:

```dart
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
```

- [ ] **Step 7.3: Replace `history_screen.dart`.**

Write `lib/features/history/history_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_heatmap.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import 'history_models.dart';
import 'session_format.dart';
import 'session_grouping.dart';
import 'session_quality.dart';
import 'session_repository.dart';

enum _Filter { all, thisMonth, personalBests, western }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _Filter _active = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: sessionsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(SsSpacing.s5_5),
            child: SsErrorBanner(message: 'Couldn\'t load sessions.'),
          ),
          data: (sessions) {
            final now = DateTime.now().toUtc();
            final filtered = _applyFilter(sessions, _active, now);
            final buckets = groupSessionsByPeriod(filtered, now: now);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                  SsSpacing.s5_5, 12, SsSpacing.s5_5, 32),
              children: [
                _Header(sessions: sessions, now: now),
                const SizedBox(height: 18),
                if (sessions.isEmpty)
                  const _EmptyEverCard()
                else ...[
                  _HeatmapCard(sessions: sessions, now: now),
                  const SizedBox(height: 18),
                  _FilterChipRow(
                    active: _active,
                    onChange: (f) => setState(() => _active = f),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const _EmptyFilterCard()
                  else
                    for (final b in buckets) ...[
                      const SizedBox(height: 6),
                      SsKicker(b.heading.toUpperCase()),
                      const SizedBox(height: 8),
                      SsListCard(
                        children: [
                          for (final s in b.sessions) _SessionRow(session: s),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

List<Session> _applyFilter(List<Session> all, _Filter f, DateTime now) {
  return switch (f) {
    _Filter.all => all,
    _Filter.thisMonth => all
        .where((s) =>
            s.startedAt.year == now.year && s.startedAt.month == now.month)
        .toList(),
    _Filter.personalBests => all.where((s) => s.isPersonalBest).toList(),
    // TODO: requires Knife.category enum field — same situation as the
    // Knives list. Currently a no-op filter.
    _Filter.western => all,
  };
}

class _Header extends StatelessWidget {
  const _Header({required this.sessions, required this.now});
  final List<Session> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final earliest = sessions.isEmpty
        ? null
        : sessions
            .map((s) => s.startedAt)
            .reduce((a, b) => a.isBefore(b) ? a : b);
    final span = earliest == null
        ? 0
        : now.difference(earliest).inDays.clamp(0, 84);
    final kicker = sessions.isEmpty
        ? 'No sessions yet'
        : '$span ${span == 1 ? "day" : "days"} · '
            '${sessions.length} ${sessions.length == 1 ? "session" : "sessions"}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SsKicker(kicker),
        const SizedBox(height: 6),
        const Text(
          'History',
          style: TextStyle(
            fontSize: SsFontSize.h1Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
      ],
    );
  }
}

class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({required this.sessions, required this.now});
  final List<Session> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final intensities = _intensitiesFromSessions(sessions, now);
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SsKicker('Practice rhythm'),
              const Spacer(),
              const Text(
                'less',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
              const SizedBox(width: 6),
              for (final c in const [
                SsColors.hairline,
                SsColors.signalGoodTint,
                SsColors.goodTint40,
                SsColors.signalGood,
              ]) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 3),
              ],
              const SizedBox(width: 3),
              const Text(
                'more',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SsHeatmap(intensities: intensities),
        ],
      ),
    );
  }
}

/// Build 84 chronological intensity cells (oldest → today).
List<int> _intensitiesFromSessions(List<Session> sessions, DateTime now) {
  const window = 84;
  final today = DateTime.utc(now.year, now.month, now.day);
  final earliest = today.subtract(const Duration(days: window - 1));
  final counts = <int, int>{};
  for (final s in sessions) {
    final day = DateTime.utc(
        s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (day.isBefore(earliest) || day.isAfter(today)) continue;
    final key = day.difference(earliest).inDays;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return List<int>.generate(window, (i) {
    final n = counts[i] ?? 0;
    if (n == 0) return 0;
    if (n == 1) return 1;
    if (n == 2) return 2;
    return 3;
  });
}

class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({required this.active, required this.onChange});
  final _Filter active;
  final ValueChanged<_Filter> onChange;

  @override
  Widget build(BuildContext context) {
    final entries = <(_Filter, String)>[
      (_Filter.all, 'All knives'),
      (_Filter.thisMonth, 'This month'),
      (_Filter.personalBests, 'Personal bests'),
      (_Filter.western, 'Western'),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (f, label) = entries[i];
          return SsFilterChip(
            label: label,
            selected: active == f,
            onTap: () => onChange(f),
          );
        },
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final pct = (session.inBandFraction * 100).round();
    final pillTone = pct >= inBandGoodPct
        ? SsPillTone.good
        : pct >= inBandWarnPct
            ? SsPillTone.warn
            : SsPillTone.bad;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/sessions/${session.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          session.knifeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: SsFontSize.body,
                            fontWeight: FontWeight.w600,
                            color: SsColors.ink,
                          ),
                        ),
                      ),
                      if (session.isPersonalBest) ...[
                        const SizedBox(width: 8),
                        const SsStatusPill(
                            label: 'Best', tone: SsPillTone.brass),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${relative(session.startedAt)} · ${session.strokes} strokes · ${formatDur(session.duration)}',
                    style: const TextStyle(
                      fontSize: SsFontSize.caption,
                      color: SsColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            SsStatusPill(label: '$pct%', tone: pillTone, mono: true),
          ],
        ),
      ),
    );
  }
}

class _EmptyEverCard extends StatelessWidget {
  const _EmptyEverCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your first session is waiting',
            style: TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick a knife and walk through the flow — your sharpening log lives here.',
            style: TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.knives),
            child: const Text('Browse knives'),
          ),
        ],
      ),
    );
  }
}

class _EmptyFilterCard extends StatelessWidget {
  const _EmptyFilterCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(18),
      child: const Text(
        'Nothing matches that filter.',
        style: TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.inkMuted,
        ),
      ),
    );
  }
}
```

- [ ] **Step 7.4: Verify clean.**

Run: `flutter analyze`
Expected: No new issues.

- [ ] **Step 7.5: Smoke-check History manually (if emulator available).**

Run the app and tap the History tab. Expect: header `"58 days · 10 sessions"` (numbers depend on `today's date - earliest fixture session`), heatmap with sparse cells (one per session day), four chips, and grouped session list (ordered by recency). Tap a row → Summary opens; "Done" pops back to History (preserving the tab). Tap "Personal bests" chip → only s-001 visible; tap "All knives" → all visible. Tap "Western" → list unchanged (visual-only filter). Skippable if no emulator.

- [ ] **Step 7.6: Commit.**

```bash
git add lib/features/history/session_grouping.dart lib/features/history/history_screen.dart lib/design_system/components/ss_heatmap.dart
git commit -m "feat(history): real History screen with heatmap + grouped log

12x7 SsHeatmap card, three functional filters (All / This month
/ Personal bests) plus Western as a visual-only stub, grouped
session log (This week / Last week / monthly buckets) with
empty-ever and empty-filter card states. Session rows push
into the read-only Summary screen."
```

---

## Task 8: Verify the full flow + write the stop report

**Files:**
- Create: `docs/turn-reports/turn-3.md`

- [ ] **Step 8.1: Run analyzer one more time.**

Run: `flutter analyze`
Expected: No issues.

- [ ] **Step 8.2: Build for Android to confirm compile.**

Run: `flutter build apk --debug`
Expected: `Built build\app\outputs\flutter-apk\app-debug.apk`. (Build time around 1–2 min depending on machine.)

- [ ] **Step 8.3: Smoke-test on Android emulator (deferred to user if no emulator running).**

If an emulator is available, walk the full path:

1. Launch app → Home screen renders with hero, knives strip, recent sessions.
2. Tap hero "Start" → Pre-session loads with the suggested knife's target angle.
3. Tap "Begin calibration" → Calibration animates for ~6 seconds, then auto-advances.
4. Sharpen smoke screen shows a live degree value updating from `MockBleService`.
5. Tap "End" → returns to Home (entire session stack cleared).
6. Tap a recent-session row on Home → Summary loads; tap "Done" → back to Home.
7. Tap History tab → heatmap + grouped list visible.
8. Tap a session row in History → Summary loads; tap "Done" → back to History.
9. Tap a knife on Knives → Knife detail; tap "Sharpen this knife" → Pre-session.
10. Tap a session row on Knife detail → Summary; tap "Done" → back to Knife detail.
11. Settings → "Recalibrate device" → Calibration in standalone mode → after ~6 s pops back to Settings.

If no emulator: document this as deferred verification in the report.

- [ ] **Step 8.4: Write the stop report.**

Write `docs/turn-reports/turn-3.md` covering, per the kickoff:

- File tree of created/modified
- Components extracted with usage counts (run `grep` against `lib/` for each)
- Decisions made beyond the kickoff (estimate-per-grit heuristic, supportive-line variants, Calibration timing, Heatmap intensity tiers — anything that wasn't word-for-word in the kickoff)
- Deviations from the kickoff (none expected; flag any you found)
- Recommended scope for turn 4 — the **real Sharpen view** as its own dedicated turn (arc dial CustomPainter, glance bar, low-pass smoothing, debounced haptics on band crossings, keep-screen-awake, paused state, lost-connection treatment, side-switch overlay, grit-change overlay, real strokes counter heuristic, real elapsed timer). Plus any cleanups discovered along the way (likely Knife detail's "See all" filtered-history wiring, the Sharpen smoke-screen banner removal).
- Concerns that may bite later (timing-vs-state-machine cost on the real Sharpen turn; the Calibration painter's local `dart:math` import; the `bevelSeries` synthesizer being used for the prod Summary view too once drift lands; any visual bugs the smoke-test surfaced).

Use the turn-2 report at `docs/turn-reports/turn-2.md` as a structural template.

- [ ] **Step 8.5: Commit the report.**

```bash
git add docs/turn-reports/turn-3.md
git commit -m "docs: turn-3 stop report"
```

---

## Self-review (run after writing each section above)

When the implementer reaches the end of a task, before committing they should re-read the task definition and confirm:

1. **Files match the file table** — every "Create" / "Modify" path was actually touched. Nothing extra.
2. **No `dart:math` left at the bottom of a file.** Imports always at top.
3. **No `// TODO:` is load-bearing.** The two intentional `TODO`s in this plan (Western filter chip on History; the Sharpen smoke-banner) are documented in the kickoff. Any other TODOs added during implementation must be flagged in the stop report.
4. **`flutter analyze` is clean** — not just "no errors", but zero new warnings or info messages either.
5. **Routing didn't change.** No edits to `app_router.dart` were required by any task; if a task forced one, escalate to the user before committing.
