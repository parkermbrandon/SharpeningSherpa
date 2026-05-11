# Turn 4: Real Sharpen view (core + paused + lost-connection)

Read in this order before doing anything:
1. `CLAUDE.md` (refresher on stack, conventions)
2. `docs/turn-reports/turn-3.md` (what was built, including "Concerns
   that may bite later" and the "Recommended scope for turn 4" list —
   this kickoff narrows that list)
3. `design/screens.md` § 09 (Sharpen — the centerpiece)
4. `design/translation-notes.md` § "The live sharpening view (09)" —
   smoothing, transitions, SVG → native equivalents, keep-awake, haptics
5. `design/flow.md` Journey 3 — sharpening (stack-management notes)
6. `design/components.md` and `design/ui.jsx` for component contracts
7. `lib/features/sharpening/sharpen_screen.dart` — the smoke screen
   you're replacing
8. `lib/services/ble/mock_ble_service.dart` — the synthetic angle
   stream you'll be reading (50 Hz, ±1.5° swing around target with
   ~0.3° stddev noise — band crossings happen naturally every ~2s)

If anything is missing, stop and tell me.

## Goal

Replace the smoke-screen Sharpen with the real live view: arc dial,
glance bar, smoothed needle, band-status text, debounced haptics,
keep-screen-awake, real elapsed timer, paused state, and a designed
lost-connection treatment. **Scope is deliberately bounded** — three
items the turn-3 report listed for turn 4 are explicitly out: the
side-switch overlay, the grit-change overlay, the strokes-counter
heuristic, and the post-session Summary handoff. Those land in turn 5
along with the in-flight session holder that crosses screen
boundaries.

End → Home for this turn, same as the smoke screen. Session state
stays screen-local; no `Session` is synthesized at end.

## Definition of done

1. **New design-system components.**

   - `lib/design_system/components/ss_arc_dial.dart` — `SsArcDial`
     widget wrapping a `CustomPainter` half-circle bevel gauge.
     - Visible range: 5°–35° (display props `minDeg` / `maxDeg`,
       defaults documented).
     - Renders: outer arc (hairline2 stroke), major ticks every 5° at
       {10, 15, 20, 25, 30} in `ink`, minor ticks at intermediate 5°
       boundaries in `inkMuted`, target marker (short thick steel-deep
       line at `targetDeg`), tolerance band (filled arc segment
       between `target ± tolerance`, `signalGood` at 0.12 alpha), and
       the needle (3px stroke from center to perimeter at the angle
       corresponding to `currentDeg`).
     - Big numeric readout overlay centered below the arc: mono digits
       at `num2xl`, `°` suffix dimmer at `h2`. Same typography family
       as the smoke screen's `_LiveAngle` for continuity.
     - Status-line text below the readout: "IN BAND" /
       "TOO STEEP +N.N°" / "TOO SHALLOW −N.N°" — colored to match
       state. The deviation value uses the **raw** reading, not the
       smoothed value (per `translation-notes.md` § 09).
     - Props: `currentDeg` (the smoothed value, or last-known when
       paused/lost), `targetDeg`, `toleranceDeg`, `rawDeg` (for the
       status line's `+N.N°` magnitude), `state` (an enum
       `{inBand, tooSteep, tooShallow, paused, lost}`), and an
       optional `onTap` for tap-to-pause.
     - GestureDetector wraps the full painter area; tap fires
       `onTap` when provided. State color transitions animate over
       120ms (`kBandTransitionMs`).
     - Hit-test caveat: paused-state and lost-state overlays
       (centered "Resume" button on pause, banner on lost) are
       rendered by the parent (`sharpen_screen.dart`) layered on top
       of the dial, not by the painter — keeps painter pure.

   - `lib/design_system/components/ss_glance_bar.dart` — `SsGlanceBar`
     widget. Row of 21 vertical bars, center bar (index 10) is the
     target peg. Each bar represents `tolerance / 5` ≈ 0.2° of band-
     width.
     - Lit bar index: `((currentDeg - targetDeg) / toleranceDeg * 5)
       .round().clamp(-10, 10) + 10`.
     - Lit bar gets a glowing `BoxShadow` — `signalGood` halo when in
       band, `signalBad` when out. Bars between center and lit-bar
       get a "trail" tint when out of band; in-band only the center
       peg and lit bar are colored.
     - Each bar is an `AnimatedContainer` (120ms) so color transitions
       feel uniform with the dial.
     - Paused state: all bars dim to `inkMuted`.
     - Lost state: all bars dim to `hairline2`.
     - Props mirror `SsArcDial`: `currentDeg`, `targetDeg`,
       `toleranceDeg`, `state`.

2. **Shared module files (sharpening).**

   - `lib/features/sharpening/sharpen_constants.dart` — named
     constants:
     - `kToleranceDeg = 1.0` with `// TODO: wire to GATT Tolerance
       Band (0xf7a30004) when firmware lands`. Used by `SsArcDial`
       and the band-status logic.
     - `kEmaAlpha = 0.3` (per `translation-notes.md` § 09).
     - `kLostConnSampleGap = Duration(seconds: 2)`.
     - `kHapticDebounce = Duration(milliseconds: 500)`.
     - `kBandTransitionMs = 120`.

   - `lib/features/sharpening/angle_smoother.dart` — `AngleSmoother`
     class. Constructor takes `alpha`. Method `update(double raw)
     → double` runs a one-pole EMA: `s = alpha * raw + (1 - alpha)
     * s_prev`. First call seeds `s = raw` so there's no warm-up
     period visible to the user. Pure, no Riverpod.

   - `lib/features/sharpening/session_clock.dart` — `SessionClock`
     class. Tracks `startedAt: DateTime`, `pausedSegments:
     List<Duration>`, and `currentPauseStart: DateTime?`. Methods:
     - `pause(DateTime now)` — sets `currentPauseStart = now` if not
       already paused.
     - `resume(DateTime now)` — appends `now - currentPauseStart` to
       `pausedSegments`, clears `currentPauseStart`.
     - `elapsed(DateTime now) → Duration` — returns
       `(now - startedAt) - sum(pausedSegments) - (currentPauseStart
       != null ? now - currentPauseStart : Duration.zero)`.
     - Pure value class; no streams, no listeners.

3. **`sharpen_screen.dart` — full rewrite** per
   `design/screens.md` § 09. Replace the smoke screen entirely.
   - `ConsumerStatefulWidget` so it can listen to providers AND hold
     local state.
   - State fields per the design walkthrough:
     `AngleSmoother _smoother` (alpha = `kEmaAlpha`),
     `SessionClock _clock` (started in `initState`),
     `Ticker _ticker` (60 Hz, drives elapsed-time `Text` rebuilds
     and the lost-conn gap check — *not* the dial repaint, which
     happens on angle-stream values),
     `DateTime? _lastSampleAt`, `bool _isPaused`, `bool _isLost`,
     `double? _smoothedDeg`, `bool _inBand` (derived from RAW),
     `DateTime? _lastHapticAt`.
   - In `initState`:
     - Construct `_smoother` and `_clock`.
     - Set up the ticker via `SingleTickerProviderStateMixin`.
     - Enable wakelock via `WakelockPlus.enable()` (gate this on the
       user's "Keep screen awake" setting once that wiring exists; for
       now just always enable — the setting row in `12-settings`
       isn't functional yet).
   - Wire `ref.listen(angleStreamProvider, ...)` in `build` (or use
     `ref.listenManual` in `initState`):
     - On new raw `r`: set `_lastSampleAt = DateTime.now()`; if
       `_isPaused`, skip; if `_isLost`, clear `_isLost` and
       `_clock.resume(now)` (auto-resume on sample return). Otherwise
       `_smoothedDeg = _smoother.update(r)`. Compute `nowInBand =
       (r - target).abs() <= kToleranceDeg` from the RAW value.
       If `nowInBand != _inBand` and `now - _lastHapticAt >
       kHapticDebounce`, fire `HapticFeedback.mediumImpact()`,
       update `_inBand`, `_lastHapticAt`. Call `setState` (or trigger
       a `ValueNotifier`-driven rebuild on the dial/glance subtree
       only — implementer's call, profile if jank).
   - Wire `ref.listen(connectionStateProvider, ...)`: when state
     becomes `disconnected` or `disconnecting`, set `_isLost = true`
     and `_clock.pause(now)`.
   - Ticker callback (every frame): if `_lastSampleAt != null &&
     now - _lastSampleAt > kLostConnSampleGap && !_isLost`, set
     `_isLost = true` and `_clock.pause(now)`. Rebuild elapsed-time
     text only (extract to a `ValueListenableBuilder` if the rebuild
     scope feels too big).
   - `dispose`: `_ticker.dispose()`, `WakelockPlus.disable()`.

   - **Layout** per § 09:
     - AppBar (existing): back chevron / centered knife name + "{first
       selected grit} · left side" / connection dot. Knife name and
       grit/side stay hardcoded as in the smoke screen (side-switch
       overlay deferred to turn 5).
     - Body, top → bottom:
       1. `SsArcDial` (full-width, fixed aspect, padded). Tap → pause.
       2. `SsGlanceBar` immediately below the dial.
       3. Stats row card: Target / Strokes / Time. Carry over the
          `_StatsRow` / `_StatCell` layout from the smoke screen
          (re-declare them in the rewritten file) but the Time cell
          now binds to `_clock.elapsed(now)` formatted as `mm:ss`
          (or `h:mm:ss` if elapsed ≥ 1 hour). STROKES stays `'—'`.
       4. Action row: Pause/Resume (primary, ink) and End (parchment,
          error-text) side-by-side per § 09. End behavior unchanged:
          pops back to `/home`. Pause button label swaps to "Resume"
          while `_isPaused`; the Pause button hides entirely while
          `_isLost` (session is auto-paused, button is meaningless).
     - Overlay layer (in a `Stack`):
       - When `_isPaused`: a centered translucent "Resume" pill
         button over the dial. Tap anywhere on the dial also resumes.
       - When `_isLost`: a parchment banner at the top of the body
         (below AppBar, above the dial): icon + "Connection lost"
         (signalBad text) + subtext "Trying to reconnect…" + an
         animated 2-dot pulse. Auto-dismisses on reconnect with a
         200ms slide-out. The Pause button hides while lost
         (session is auto-paused).

4. **Pause / resume.**
   - Pause button taps and dial taps both toggle `_isPaused`.
   - On enter: `_clock.pause(now)`, `WakelockPlus.disable()`. Dial
     freezes at `_smoothedDeg`; glance bar shows paused-state
     coloring. Button label becomes "Resume".
   - On exit: `_clock.resume(now)`, `WakelockPlus.enable()`. Color
     returns. Smoother is not reset — the next raw sample feeds back
     into the existing EMA state. (A long pause may produce a brief
     visual snap on resume as the EMA catches up; this is acceptable
     and matches user intuition.)
   - Paused state does NOT auto-resume from anything; only an
     explicit user action.
   - **Tap-dial while `_isLost`:** inert. No state change. The
     session is already auto-paused and there's nothing for the user
     to pause/resume until connection returns.

5. **Lost-connection treatment** (default, designed for this turn —
   surface as "Claude-designed default, not design-team approved" in
   the stop report).
   - Triggers: BLE connection state → `disconnected` / `disconnecting`,
     OR no angle sample for `kLostConnSampleGap` (2 seconds).
   - Visual: needle freezes at last `_smoothedDeg`, recolored to
     `hairline2`; glance bar bars all `hairline2`; banner overlay at
     top of body shows "Connection lost — trying to reconnect…" with
     an animated dot pulse; Pause button hides; End button stays
     active.
   - Auto-recovery: first fresh angle sample (or BLE state →
     `connected`) clears `_isLost`, resumes `_clock`, slides the
     banner out over 200ms. No user confirm.
   - End-during-lost behavior: same as normal End — pops to `/home`.

6. **Keep-awake.** Add `wakelock_plus` to `pubspec.yaml` (latest
   stable; check pub.dev). Enable in `initState`, disable in
   `dispose`. Disable on pause; re-enable on resume. **This is a new
   top-level dependency — flag in the stop report.**

7. **Haptics.** `HapticFeedback.mediumImpact()` on band-crossing
   transitions, debounced by `kHapticDebounce` (500ms). Fire on both
   directions (entering AND leaving the band). The first sample of
   the session does not fire (no transition yet).

8. **Smoothing.** `AngleSmoother(alpha: kEmaAlpha)` for the needle
   and glance bar position. Band-status (`_inBand`, the status-line
   "+N.N°" magnitude) reads from RAW. This split is the entire point
   of `translation-notes.md` § 09's smoothing guidance — keep them
   separate.

9. **`flutter analyze` clean** (modulo the three persistent
   `flutter_blue_plus:windows` warnings) and **`flutter build apk
   --debug` succeeds.** Manual smoke test (deferred to user with
   running emulator): Home → Knives → Knife detail → "Sharpen this
   knife" → Pre-session → Calibration auto-advance → **Sharpen with
   live arc dial swinging through the band every ~2s (mock service's
   natural rhythm), color transitions on band crossings, haptic
   pulse on each transition, elapsed timer counting up in mm:ss, tap
   dial to pause / Pause button to pause, tap dial again or Resume
   to continue**, End → Home. For lost-connection verification:
   document in the stop report how to trigger it (e.g., hot-restart
   the screen, kill the angle stream via debugger, or add a
   `kDebugMode`-gated long-press on the connection dot that calls
   `bleServiceProvider`'s `service.disconnect()` for 3s then
   `connect()` — implementer's call which is least invasive).

## Non-goals

- Do NOT implement the **side-switch overlay**. Side stays hardcoded
  `"left"` in the AppBar subtitle. This lands with the in-flight
  session holder in turn 5.
- Do NOT implement the **grit-change overlay**. Grit stays hardcoded
  to `kGrits.first.label`. Same handoff blocker.
- Do NOT implement the **strokes-counter heuristic**. The STROKES
  stat cell stays `'—'`. Without firmware, any heuristic is
  unprincipled noise.
- Do NOT implement **post-session Summary wiring**. End → `/home`;
  no `Session` synthesis; no fixture-repo writeback. The in-flight
  session holder + Summary handoff is turn 5's anchor.
- Do NOT propagate **pre-session selections** (target angle, grit
  list) into Sharpen. Same handoff blocker. `targetDeg` reads from
  `Knife.targetAngle`; tolerance reads from `kToleranceDeg`.
- Do NOT add **sensor-unavailable** or **can't-stabilize-after-Ns**
  treatments on Calibration. Calibration is unchanged from turn 3.
- Do NOT add **voice coaching**, **Apple Health export**, **share
  sheet**, or **add-note modal**.
- Do NOT add **tests**.
- Do NOT add **drift persistence** or replace in-memory repositories.
- Do NOT add **dependencies other than `wakelock_plus`** without
  asking.
- Do NOT polish animations beyond what the kickoff explicitly
  specifies (120ms band-color transitions, 200ms lost-conn banner
  slide-out).

## Decisions baked in (from brainstorming)

- **Scope: core view + paused + lost-conn.** Side/grit overlays,
  strokes heuristic, and Summary handoff explicitly deferred to
  turn 5. The four deferrals share a common blocker — they all need
  an in-flight session holder that survives Pre-session →
  Calibration → Sharpen → Summary.
- **End → Home.** No Summary handoff this turn. Session state stays
  screen-local in `_SharpenScreenState`. Riverpod scoping waits for
  turn 5 when handoff actually demands it.
- **Lost-conn = BLE disconnect OR angle-stream gap >2s.** Whichever
  fires first. Catches both true link drops and silent stream stalls
  (real failure modes on actual hardware).
- **Pause UX = button + tap-anywhere-on-dial.** Hands-on-knife
  ergonomics; big tap target is forgiving with wet or gloved hands.
  Resume uses the same gestures.
- **Tolerance = hardcoded `kToleranceDeg = 1.0`.** Single constant
  with a `// TODO: wire to GATT Tolerance Band` comment. Matches
  turn-3's `_minutesPerGrit` placeholder pattern. Migration path is
  clear when firmware lands.
- **Smoothing split: needle/glance read smoothed, band-status reads
  RAW.** Per `translation-notes.md` § 09: smoothed value for the
  visual (prevents needle jitter), raw value for the band detection
  (fast color feedback). `kEmaAlpha = 0.3` per the same doc.
- **Lost-conn visual is a Claude-designed default.** Banner +
  greyed dial + auto-pause + auto-resume. The design team flagged
  this as critical-and-undesigned; surface in the stop report so
  they can revise.
- **Two painters, not one.** `SsArcDial` and `SsGlanceBar` are
  separate components. Mirrors the design's mental model and keeps
  hit-testing for tap-to-pause simple.
- **`wakelock_plus` is a new top-level dependency.** Already
  approved by this kickoff; flag the version chosen in the stop
  report.

## Stop & report

When done, stop and write the report directly to
`docs/turn-reports/turn-4.md` as part of this turn (not chat-only).
Cover:

- File tree of what was created / modified / deleted
- Components extracted and their usage count
- The exact `wakelock_plus` version pinned
- Any decisions made that weren't specified, with rationale
- Any deviations from this prompt, with rationale
- The lost-connection visual treatment — call it out specifically as
  "designed by Claude in turn 4, needs design-team review"
- Recommended scope for turn 5 — likely the **in-flight session
  holder + Summary handoff + side/grit overlays + strokes
  heuristic**, plus any cleanups discovered along the way
- Any concerns about screen-level decisions or painter performance
  that might bite later (particularly the per-frame repaint cost of
  the dial + glance bar at 50 Hz; profile if jank is visible)

Then stop. Do not begin the in-flight session holder, the Summary
handoff, the side-switch overlay, the grit-change overlay, the
strokes-counter heuristic, Onboarding, or Pairing.
