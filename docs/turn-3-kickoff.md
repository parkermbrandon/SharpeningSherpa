# Turn 3: Session flow (without Sharpen depth) + History

Read in this order before doing anything:
1. `CLAUDE.md` (refresher on stack, conventions)
2. `docs/turn-reports/turn-2.md` (what was built and how, including
   "Concerns that may bite later")
3. `design/screens.md` § 07 (Pre-session), § 08 (Calibration), § 09
   (Sharpen — for the stub's contract), § 10 (Summary), § 11 (History)
4. `design/flow.md` (Journey 3 — sharpening, Journey 4 — history,
   Journey 5 — standalone calibration from Settings)
5. `design/translation-notes.md` § "The live sharpening view (09)" — for
   what we're explicitly *not* building this turn
6. `design/components.md` and `design/ui.jsx` for the components used

If anything is missing, stop and tell me.

## Goal

Build out the sharpening session flow with deliberately limited Sharpen
depth, then add the History tab. Pre-session, Calibration (animated
placeholder), Sharpen (smoke screen), Summary (read-only), and History
(real). The full real Sharpen — arc dial, glance bar, smoothing,
haptics, keep-awake, paused/lost-connection states — is a dedicated
turn after this one and is **explicitly out of scope** here.

This turn keeps risk contained: no real-time state machine, no BLE
smoothing, no `CustomPainter` for the centerpiece dial. The Sharpen
screen wires `angleStreamProvider` for a single live number so we
prove the pipe works, but the bespoke visualization waits.

## Definition of done

1. **Pre-session screen** (`lib/features/sharpening/pre_session_screen.dart`)
   — Replace the placeholder with a real implementation per
   `design/screens.md` § 07. Reads the knife by `knifeId` route param.
   - Knife card (read-only): `SsKnifePhoto` + name + meta + steel pill +
     lifetime strokes. Same visual language as Knife detail.
   - Target-angle stepper: kicker + recommendation hint
     (`"Recommended for {type} · {angle}°"` derived from `Knife.type`
     and `Knife.targetAngle`), card with − / numeric / + (clamped 8–30,
     0.5° step), tick row below highlighting the closest of
     {10°, 15°, 20°, 25°, 30°}. Defaults to the knife's `targetAngle`.
   - Grit progression: list card of 4 hardcoded grits — #400 / #1000 /
     #3000 / #8000 — each with a checkbox, label, locked educational
     sub-text ("Repair edge" / "Set bevel" / "Refine" / "Polish"), and
     a small "position-on-the-scale" bar. Footer: "{N} stages selected
     · Est. {M} min" (estimate is `selectedCount * 4` minutes; flag as
     a guess in the report).
   - CTA "Begin calibration" — disabled when zero grits selected.
     Pushes `/sharpening/:knifeId/calibration`.
   - **No persistence and no cross-screen state holder.** Selections
     are screen-local. Downstream screens (Calibration, Sharpen) don't
     consume them this turn.

2. **Calibration screen** (`lib/features/sharpening/calibration_screen.dart`)
   — Replace the placeholder per `design/screens.md` § 08. The screen
   already takes a `mode: CalibrationMode` parameter (`session` or
   `standalone`); honor both modes per `design/flow.md`.
   - Crosshair / level dial via `CustomPainter`: concentric circles,
     angle ticks, center "good" zone, a moving dot.
   - Drive the dot from a **local `Timer.periodic` sine generator**, NOT
     from `angleStreamProvider`. Animate three states with a fixed
     timeline:
     - 0–3s: "Looking for level" — dot wanders in an outer band, status
       pill text matches.
     - 3–6s: "Steady — locking baseline" — dot snaps to center with
       jitter, countdown numeral overlays the dial (3, 2, 1).
     - 6s: Done. In `session` mode, replace with `/sharpening/:knifeId/sharpen`.
       In `standalone` mode, pop back to Settings.
   - Help link "Watch the 30-second guide" → "coming soon" snackbar.
   - **No real BLE-driven stable detection this turn.** That state
     machine ships with the real Sharpen turn. Document the placeholder
     timing explicitly in the stop report.

3. **Sharpen smoke screen** (`lib/features/sharpening/sharpen_screen.dart`)
   — Deliberately minimal per the user's call to defer the centerpiece.
   - Header: back chevron / centered knife name + "{first selected
     grit} · left side" / live status dot from `connectionStateProvider`.
     (Side is hardcoded "left" — the side-switch UI ships with the real
     Sharpen turn.)
   - **One** big numeric live readout from `angleStreamProvider`,
     formatted to 0.1°. No smoothing — bind the raw stream. No color
     transitions. This proves the BLE pipe works end-to-end and gives
     us something concrete to point at.
   - Stats row card: Target (placeholder — knife's `targetAngle`),
     Strokes ("—"), Time (placeholder, `00:00`).
   - Action row: a single full-width "End" button (parchment, error
     text). On tap → pop all the way to `/home` (clears the entire
     session stack per `design/flow.md` Journey 3 stack-management
     notes).
   - **Explicitly NOT building:** arc dial, glance bar, smoothing,
     low-pass filter, haptics, keep-awake, in-band/out-of-band color
     state, IN BAND / TOO STEEP / TOO SHALLOW status text, Pause
     button, lost-connection treatment, side-switch overlay,
     grit-change overlay, strokes counter heuristic, real elapsed
     timer. All of these belong to the dedicated Sharpen turn. Leaving
     them out is the point.

4. **Summary screen** (`lib/features/sharpening/summary_screen.dart`)
   — Real implementation per `design/screens.md` § 10. The route
   already exists at `/sessions/:sessionId`. Read-only mode only this
   turn — reachable from existing fixture session rows on Home, Knife
   detail, and (after Task 5 lands) History.
   - Top row: back / "Session complete" kicker / share icon (→ snackbar).
   - Knife header: small `SsKnifePhoto` + name + "{date} · {time} · {duration}".
   - Hero score card: big "% in band" number (from
     `Session.inBandFraction`), supportive sentence chosen from a small
     library keyed off the data (best/improvement/consistency/normal —
     pick a sensible 4-variant rotation; document in the report), and
     a **bevel-vs-time sparkline** drawn from `Session.bevelSeries`
     against the green tolerance band (`targetAngleDeg ± toleranceDeg`).
     Brass "Personal best" ribbon top-right when `isPersonalBest`.
   - Stats grid (3 cells): Strokes / Avg dev / Max dev (from
     `avgDeviationDeg` / `maxDeviationDeg`).
   - "By grit" list card — per-grit progress bar + strokes + % in band
     from `Session.gritBreakdown`. Hide the whole card when
     `gritBreakdown` is null (older fixture sessions). At least 3 of
     the 10 fixture sessions should be updated to include a
     `gritBreakdown` so the card has something to render in dev.
   - Footer actions: "Add note" (→ snackbar), "Done" (→ `context.pop()`
     so it returns to whichever screen pushed Summary — Home, Knife
     detail, or History. Read-only path only this turn; the
     "Done → clear stack to Home" behavior from `design/flow.md`
     Journey 3 belongs to the post-session path that doesn't ship until
     the real Sharpen turn).
   - **Empty `bevelSeries`** — at least half the fixture sessions
     should be updated to have ~100 samples synthesized around target
     angle so the sparkline has something to plot. Sessions with empty
     `bevelSeries` render the sparkline area as `SsCard` containing
     `SsKicker` "No live data captured for this session" — don't crash.

5. **History screen** (`lib/features/history/history_screen.dart`) —
   Real implementation per `design/screens.md` § 11.
   - Header: kicker `"{N days} · {M sessions}"` + "History" headline.
     Days = days between earliest session and today (capped at 84).
   - **Activity heatmap** card: 12×7 grid of cells. Cell intensity is
     derived from session count per day (0 = empty, 1 = low,
     2 = medium, 3+ = high). 84-cell window, ending today. Use the
     three `signalGood`-tinted token colors plus `hairline` for empty.
     Legend "less ◯◯◯◯ more" rendered with token colors. Cells
     non-interactive this turn.
   - Filter chips: All knives / This month / Personal bests / Western.
     - **Functional:** All, This month (sessions with
       `startedAt.month == today.month && .year == today.year`),
       Personal bests (`isPersonalBest`).
     - **Visual-only with `// TODO`:** Western (requires
       `Knife.category` enum field; same situation as Knives list
       turn 2).
   - Grouped session log: bucket sessions by relative date heading —
     "This week", "Last week", then "{Month name}" for everything
     older. Each bucket renders as `SsListCard`. Each row: knife name +
     optional Best ribbon / time label / strokes / duration / "% in
     band" `SsStatusPill`. Tap → `/sessions/:sessionId`.
   - Empty state: parchment `SsCard` with body
     `"Your first session is waiting"` + a CTA "Browse knives" →
     `/knives`. Heatmap card hides in this state.
   - Filter-with-no-matches: same empty card, body
     `"Nothing matches that filter"`, no CTA.

6. **Wiring & cleanups from turn-2 report:**
   - Lift `_relative(DateTime)` and `_dur(Duration)` from
     `home_screen.dart` and `knife_detail_screen.dart` into a shared
     `lib/features/history/session_format.dart` (the file already
     exists with `session_quality.dart`; co-locate). Replace both
     callsites. History will need both helpers too.
   - Update fixture sessions per Task 4: ≥5 sessions with synthesized
     `bevelSeries` (~100 samples around target with realistic noise),
     ≥3 with non-null `gritBreakdown`.
   - The Knife detail "See all" → History intent is documented in
     `design/flow.md` as filtering History to that knife. **Defer
     this turn** — leave the existing snackbar in place. Document as a
     turn-4 follow-up.

7. **Component extractions** — extract patterns used 2+ times into
   `lib/design_system/components/` with the `Ss` prefix per
   `design/translation-notes.md`. Likely candidates (but let real use
   drive the call, per turn-2's discipline):
   - `SsStepper` — Pre-session target-angle stepper. The Add-knife
     screen has a similar pattern that could be migrated, but only do
     so if the existing implementation matches cleanly; otherwise flag
     the duplication for a later turn rather than refactoring
     turn-2 code mid-turn.
   - `SsSparkline` — Knife detail already hand-rolls a sparkline;
     Summary needs one. Lift to a shared component, migrate Knife
     detail's existing usage.
   - `SsCheckRow` — Pre-session grit checklist; Settings doesn't
     currently use it but might later.
   - `SsHeatmap` — only History uses it; isolate anyway because of
     the painting and the token-tier color logic.

8. **States to handle** per each screen's spec:
   - Loading (briefly during initial stream subscribe — invisible in
     practice with in-memory repos)
   - Empty (Pre-session has none; History has two; Summary has the
     no-`bevelSeries` partial-empty)
   - Error (`SsErrorBanner` per turn-2 pattern; no retry flow)

9. **`flutter analyze` clean** and **`flutter run` launches without
   exceptions** on Android emulator. The full path Knives → Knife
   detail → "Sharpen this knife" → Pre-session → Calibration (~6s
   auto-advance) → Sharpen (live angle number) → End → Home works.
   The History tab renders heatmap + grouped list. Tapping a session
   row from any of Home / Knife detail / History opens Summary; "Done"
   pops back to the entry point.

## Non-goals

- Do NOT build the real Sharpen view — arc dial, glance bar, smoothing,
  haptics, keep-awake, paused/lost-connection states. Dedicated turn
  after this one.
- Do NOT implement real BLE-driven stable detection in Calibration.
- Do NOT implement Onboarding (01) or Pairing (02) screens.
- Do NOT add drift or replace in-memory repositories.
- Do NOT add a `Knife.category` enum (Western/Japanese/Folding remain
  visual-only filters on Knives list AND History).
- Do NOT add the standalone-calibration entry from Settings beyond
  honoring the existing route + mode (the row already exists in
  Settings; just make sure tapping it lands somewhere sensible).
- Do NOT implement knife-filtered History from "See all" on Knife
  detail. Leave the existing snackbar.
- Do NOT implement the Add-note modal or share sheet on Summary.
- Do NOT add tests.
- Do NOT add new top-level dependencies without asking.
- Do NOT polish animations or transitions beyond what the screens
  require (Calibration's 6-second timeline is the only deliberate
  animation).

## Decisions baked in (from brainstorming)

- **Sharpen scope deliberately deferred.** This is the central call —
  the centerpiece gets its own turn so its design loop isn't
  compressed.
- **Calibration is a timed animation, not a real state machine.**
  6-second fixed timeline (3s wandering, 3s steady-with-countdown).
- **Summary is read-only this turn.** No "session-just-completed"
  mode. No in-flight session state holder needed across Pre-session
  → Calibration → Sharpen.
- **Pre-session selections are screen-local.** Downstream screens
  don't read them. The cross-screen handoff lands with the real
  Sharpen turn.
- **Grits are a hardcoded 4-grit list** (#400/#1000/#3000/#8000) with
  no per-knife memory. Per-knife default-grit selection is a future
  enhancement.
- **Time estimate `selectedCount * 4` min** is a placeholder heuristic.
  Flag in the stop report.
- **Sharpen smoke screen wires `angleStreamProvider` for one number,
  no smoothing.** Proves the pipe end-to-end without doing the work
  that belongs to the real Sharpen turn.

## Stop & report

When done, stop and write the report directly to
`docs/turn-reports/turn-3.md` as part of this turn (not chat-only).
Cover:

- File tree of what was created/modified
- Components extracted and their usage count
- Any decisions made that weren't specified, with rationale
- Any deviations from this prompt, with rationale
- Recommended scope for turn 4 — likely the **real Sharpen view** as
  its own focused turn, plus any cleanups discovered along the way
- Any concerns about screen-level decisions that might bite later

Then stop. Do not begin the real Sharpen view, Onboarding, Pairing, or
Add-note modal.
