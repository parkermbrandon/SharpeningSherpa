# Turn 3 report — Sharpening flow + History

## Summary

Turn 3 implemented the four sharpening-flow screens (Pre-session, Calibration, Sharpen, Summary), a fully functional History screen with heatmap and grouped session log, four new `Ss`-prefixed design-system components (`SsStepper`, `SsCheckRow`, `SsSparkline`, `SsHeatmap`), and two shared utilities (`session_format.dart`, `session_grouping.dart`). The Sharpen screen is deliberately a smoke screen per the kickoff — it wires live `angleStreamProvider` data to a single readout, proving the BLE pipe end-to-end, but defers the arc dial, glance bar, smoothing, haptics, and session-lifecycle state machine to a dedicated turn. All code passes `flutter analyze` clean and compiles to a debug APK without errors.

---

## File tree

### Created

- `lib/design_system/components/ss_stepper.dart` — Numbered vertical stepper; auto-renders step-number bubbles, connector lines, and optional completion ticks. Props: `steps` (list of `SsStep` records with `title`, `subtitle`, `child`), `currentStep`.
- `lib/design_system/components/ss_check_row.dart` — Token-styled checklist row with checkbox state, label, optional subtitle, and tap callback.
- `lib/design_system/components/ss_sparkline.dart` — `CustomPainter`-backed sparkline. Supports optional horizontal band (`bandLow`/`bandHigh`), per-point dot overlay (`dotIndices`), and a configurable y-axis viewport (`yMin`/`yMax`). Used by Knife detail and Summary.
- `lib/design_system/components/ss_heatmap.dart` — 52-column × 7-row week/day activity grid. Each cell is intensity-coded from `SsColors.hairline2` (0) through `SsColors.steel` (1.0). Used by History.
- `lib/features/history/session_format.dart` — Shared `relative(DateTime)` and `formatDur(Duration)` pure functions; lifted from the near-identical private helpers that existed in `home_screen.dart` and `knife_detail_screen.dart`.
- `lib/features/history/session_grouping.dart` — `groupSessionsByPeriod()`: sorts sessions into "This week / Last week / This month / Older" buckets using UTC-anchored week boundaries.
- `lib/features/sharpening/grits.dart` — `Grit` value type + `kGrits` constant list: #400, #1000, #3000, #8000. Single source of truth shared by Pre-session and Sharpen.
- `lib/features/sharpening/calibration_painter.dart` — `CalibrationPainter` (`CustomPainter`): animated crosshair / bullseye that renders a wandering phase followed by a settling phase matching Calibration's 6s timeline.
- `lib/features/sharpening/pre_session_screen.dart` — Full Pre-session screen: angle slider (8–30° in 0.5° steps), grit checklist via `SsCheckRow`, estimated time, `SsStepper`-structured layout, Calibrate CTA.
- `lib/features/sharpening/calibration_screen.dart` — Calibration screen: animated crosshair `CustomPainter`, 6s timer (`Timer.periodic` at 30 Hz), auto-advance to Sharpen on completion via `pushReplacement`.
- `lib/features/sharpening/sharpen_screen.dart` — Smoke-screen Sharpen: live angle readout wired to `angleStreamProvider`, connection-state dot, target/strokes/time stat row, End → Home, Back → Pre-session.
- `lib/features/sharpening/summary_screen.dart` — Summary screen: hero score card with `SsSparkline` bevel trace, by-grit `LinearProgressIndicator` breakdown, stats grid, knife header, Add note / Done CTAs.
- `docs/turn-reports/turn-3.md` — This file.

### Modified

- `lib/features/history/history_screen.dart` — Full replacement: heatmap card, filter chips (`All` / `This month` / `Personal bests` / `Western` visual-only), grouped session list with period headers, session-row taps → Summary.
- `lib/features/home/home_screen.dart` — Added `SsKicker` import + wired "Sharpen" CTA on the suggested-knife hero card to route to Pre-session.
- `lib/features/knives/knife_detail_screen.dart` — Trimmed "See all" and sharpening CTA snackbar → real routes to Pre-session and Summary.
- `lib/features/knives/knives_fixtures.dart` — Added `_synthBevelSeries()` (100-sample synthetic bevel trace) and `gritBreakdown` data to the fixture sessions; sessions 001–005 now carry rich data for Summary and the sparkline.

### Deleted

*(none)*

---

## Components extracted

Usage counts verified by grep against `lib/`.

| Component | Used in |
|---|---|
| `SsStepper` | Pre-session (1×) — 1 screen |
| `SsCheckRow` | Pre-session (1× inside stepper's grit checklist) — 1 screen |
| `SsSparkline` | Knife detail hero card (1×), Summary hero score card (1×) — 2 screens |
| `SsHeatmap` | History heatmap card (1×) — 1 screen |

`SsStepper` and `SsCheckRow` have single usages now because the only other natural host (Summary) chose a `ListView`-native layout. Both components are designed for reuse in future screens (Post-session onboarding, firmware-update wizard).

---

## Decisions made beyond the kickoff

- **`dotIndices` API design on `SsSparkline`: `null` = all dots, `const []` = no dots, specific list = only those indices.** The intuitive default of an empty `const []` meaning "no dots" was identified as wrong during Summary implementation — when the caller doesn't specify `dotIndices`, the expected behavior is to mark every point (consistent with the design's sparkline examples). The explicit `null`-means-all contract was documented in the field's dartdoc.

- **`_synthBevelSeries` uses `noiseScale = tolerance * 0.6` (renamed from an earlier `noiseStd` variable).** "Std" was a misnomer: the three-uniform Box-Muller-ish estimator (`(u₁ + u₂ + u₃ − 1.5) * scale`) has an effective stddev of `scale / sqrt(3) ≈ scale * 0.577`, not `scale`. Renaming to `noiseScale` removes the false precision. The actual stddev of the synthesized noise is `tolerance * 0.6 * 0.577 ≈ tolerance * 0.35`, which produces visually realistic traces around the target without excessive outliers.

- **Brass-tinted informational banner on Sharpen replaces misuse of `SsErrorBanner`.** An earlier draft used `SsErrorBanner` (red tint, `signalBad` text) for the smoke-screen notice because it was the only banner primitive available. That was semantically wrong — an informational placeholder is not an error. The final implementation uses a raw `Container` with `SsColors.brassTint` background and `SsColors.brassInk` text, signaling "placeholder / informational" without alarming the reader.

- **`CalibrationMode` enum added to `calibration_screen.dart`.** The kickoff mentioned standalone recalibration from Settings but did not specify a parameter. An enum `{ session, standalone }` was added so the same screen handles both flows: in `session` mode it `pushReplacement`s to Sharpen on completion; in `standalone` mode it `pop`s. This surfaces in the GATT state machine (Settings → Recalibrate Device journey) without requiring a second screen.

- **`session_grouping.dart` groups by UTC week boundaries, not calendar month.** "Last week" and "This week" are more useful cognitive buckets than "this month / last month / older" for a tool people use multiple times per month. Grouping uses ISO-week-style Monday-anchored boundaries derived from `now`.

- **Estimated session time in Pre-session is `selectedGritCount × 4 minutes`.** The 4-minute-per-grit constant (`_minutesPerGrit = 4`) is clearly a placeholder with no empirical basis. It is defined as a named constant so it is easy to swap when real session-duration data is available.

- **History filter chips: `All`, `This month`, `Personal bests` functional; `Western` visual-only.** The first three filters apply meaningful predicates over `List<Session>`. `Western` has no backing field on `Session` or `Knife` (no `Knife.category` enum), so it renders as selectable but applies no filter — same pattern as Turn 2's Knives list chips. Documented inline with a `// TODO: requires Knife.category enum field` comment.

---

## Deviations from the kickoff

- **Knife detail "See all" → filtered History deferred.** The kickoff flagged this explicitly as a deferred item; consistent with that decision, the "See all" button routes to unfiltered History (`/history`). Wiring it to knife-filtered History requires either a query param on the route or a filter pre-selection mechanism that doesn't yet exist.

- **Summary "Done" button pops rather than clearing to Home.** In the post-session flow, "Done" should eventually clear the navigation stack back to Home with the session stack dismissed. As a read-only detail screen reachable from History/Knife detail, the `context.pop()` behavior is correct for those paths. The clearing behavior belongs in the Sharpen turn when real session completion is wired.

- **No tests added.** Consistent with the kickoff non-goal.

- **Emulator smoke test deferred to user.** `flutter analyze` (clean) and `flutter build apk --debug` (succeeded in 60.3s) verified. Full `flutter run` requires an interactive session with a device/emulator.

---

## Recommended scope for turn 4

The primary target for turn 4 is the **real Sharpen view**. Specific items:

1. **Arc dial `CustomPainter`** — the bespoke angle gauge with tolerance band, tick marks, and live needle position.
2. **Glance bar** — the compact top-of-screen angle + band status strip described in `design/translation-notes.md` § 09.
3. **Low-pass smoothing on the displayed angle** — simple exponential moving average over the raw `angleStreamProvider` values.
4. **Debounced haptics on band crossings** — fire `HapticFeedback.mediumImpact()` when the smoothed angle crosses `target ± tolerance`, with a 500ms debounce window.
5. **Keep-screen-awake** — `WakelockPlus` (or `wakelock`) while Sharpen is in the foreground.
6. **Paused state** — tap anywhere on the dial or tap a Pause button; BLE Session State characteristic (0x02 sharpening / 0x03 paused) drives the visual transition.
7. **Lost-connection treatment** — grey out the dial, show a reconnect banner, pause the session timer.
8. **Side-switch overlay** — prompt to flip the knife when the left-side strokes milestone is hit; dismiss to continue on the right side.
9. **Grit-change overlay** — prompt to advance to the next grit at the inter-grit milestone; feeds the real grit breakdown.
10. **Real strokes counter heuristic** — count zero-crossings or acceleration peaks from the angle stream as a proxy for whetstone strokes.
11. **Real elapsed timer** — `Stopwatch`-backed, paused when session is paused.
12. **Post-session Summary wiring** — pass the just-completed `Session` to Summary rather than loading from the fixture repository.

Opportunistic cleanups worth bundling:
- Wire Knife detail "See all" → History with a knife-id query param.
- Remove the Sharpen smoke-screen banner (the brass `Container`).
- Add `Knife.category` enum and make the Western/Japanese/Folding filter chips functional on both Knives list and History.

---

## Concerns that may bite later

- **`LinearProgressIndicator` Material 3 `trackGap` visual gap on Summary's by-grit card.** Material 3 introduces a default gap between the track and the indicator tip. If this renders visibly on the emulator, add `trackGap: 0` to the `LinearProgressIndicator` constructor (Flutter ≥ 3.19) or set it via `ProgressIndicatorThemeData` in `theme.dart`.

- **`SsSparkline` repaint cost.** The `shouldRepaint` guard now uses `listEquals` (from `package:flutter/foundation.dart`) for the `series` and `dotIndices` lists, preventing repaints when the list contents are identical but the reference changed. This is adequate for the current data volumes (≤ 100 points). For live-Sharpen use the widget will receive a new series every ~50 Hz tick; the guard helps but a `RepaintBoundary` wrapper may be warranted if profiling reveals jank.

- **Sharpen back chevron and End button have different exit destinations (by design), but this may confuse users.** Back pops to Pre-session (reconfigure intent); End goes to Home (abandon session intent). This distinction is documented with a comment in `sharpen_screen.dart`. Worth user-testing before the real Sharpen lands to confirm the mental model is clear.

- **`OutlinedButton` theme gap on Summary's "Add note" CTA.** The Material 3 `OutlinedButton` has an `IconButton`-style tap-target gap that may leave visible padding between the button and the `ElevatedButton("Done")` beside it. If it looks unbalanced on device, add a `ButtonStyle` override to reduce `tapTargetSize` or use a `TextButton` with a border decoration instead.

- **Safe-area padding not accounted for on Summary's bottom CTA row.** The floating `Positioned` row (Add note / Done) is offset 16 px from the bottom of the `Stack`, which does not account for device home-indicator insets. This will be partially obscured on gesture-navigation phones. Fix by wrapping the row in `SafeArea(top: false)` or reading `MediaQuery.of(context).padding.bottom`.

- **Calibration's 6s timer is a placeholder that drives no real state machine.** The timer ticks at 30 Hz through a wander phase and a settle phase for visual effect, but no GATT Calibration Command (`0x01`) is written to the device, and no Session State notification is awaited. The real calibration flow must write the command, wait for the IMU to settle (signaled by the Session State characteristic), and only then advance. The placeholder is adequate for prototype demo; it becomes a correctness bug when firmware lands.

- **`_minutesPerGrit = 4` in Pre-session is unprincipled.** The estimated session time shown before a session (`selectedCount × 4 min`) has no empirical backing. It will be wrong for every user. Replace with a per-user moving average once the Drift persistence layer lands and real session durations are available.

- **`_relative` / `_dur` duplication is now resolved.** Turn 2 flagged this as a concern; `session_format.dart` was extracted in commit `31d5af4` and `home_screen.dart` / `knife_detail_screen.dart` were updated to import the shared functions.

---

## Verification status

### `flutter analyze`

```
Package flutter_blue_plus:windows references flutter_blue_plus_winrt:windows as
the default plugin, but the package does not exist, or is not a plugin package.
(×3 — known flutter_blue_plus Windows-platform non-issue, not a Dart analyzer error)

Analyzing SharpeningSherpa...
No issues found! (ran in 1.8s)
```

The three `flutter_blue_plus:windows` warnings are plugin-manifest warnings from the package's `pubspec.yaml`, not Dart analysis issues. They appear on every `flutter analyze` / `flutter build` invocation regardless of target platform and cannot be suppressed from the consumer project. The analysis result is clean.

### `flutter build apk --debug`

```
Running Gradle task 'assembleDebug'...                             60.3s
✓ Built build\app\outputs\flutter-apk\app-debug.apk
```

Build succeeded in 60.3s. APK at `build/app/outputs/flutter-apk/app-debug.apk`.

### Emulator smoke test

Deferred to user. An interactive session with a running emulator or physical device is required for `flutter run`.
