# Screens

One section per screen, in flow order. For each: purpose, layout
skeleton, components used, copy notes (locked vs filler), states to
handle, interactions, data needs.

Layouts are described as a vertical stack from top to bottom. Pixel
measurements are intentionally omitted — read the JSX in
`screens/<file>.html` for those, but don't treat them as authoritative.

The `IOSDevice` bezel wraps every screen in the prototype; in this
document I describe only the screen contents inside it.

---

## 01 Onboarding — `screens/01-onboarding.html`

**Purpose.** First launch. Sets tone (patient craft) and previews the
three things the app does, before asking for any commitment.

**Layout (top → bottom).**
1. Decorative angle-mark wheel SVG, faint, top-right (visual motif).
2. Pagination dots — three, first active. Hints at a multi-step intro.
3. Logomark + wordmark "Sharpening Sherpa" in brass.
4. Hero copy: three-line headline + supporting paragraph.
5. Three "promise" cards: kicker (`01`/`02`/`03`) + title + body.
6. Primary CTA "Begin →" + secondary "Have a Sherpa already? Sign in".

**Components.** `IconChevR`, generic card pattern, inline brass
logomark SVG.

**Copy.** Headline + three promises are **locked brand copy** —
review with marketing before changing wording. Promise titles ("See
your bevel", "Build the habit", "Earn the patina") are deliberately
voice-y. The "Sign in" affordance is the only piece of copy that's
mechanical and could be regenerated.

**States.**
- *Default* (shown).
- *Multi-page intro* — pagination dots imply 3 pages but only this
  first one is designed. Either build pages 2 and 3 (not designed yet,
  flag back to design) or remove the dots.
- *Returning user* — "Sign in" path is not designed past this link.
- *Loading / error* — none, screen is static.

**Interactions.**
- "Begin" → `02-pairing.html` (pairing flow).
- "Sign in" → not implemented; design needed.
- Pagination dots are not interactive in the prototype.

**Data.** None. Static content.

---

## 02 Pairing — `screens/02-pairing.html`

**Purpose.** Pair the Bluetooth clip ("Sherpa S1") with the phone.

**Layout.** Steel-deep gradient background (the only screen besides
the Home hero card to use it).
1. Top row: "Step 2 of 4" left, "Skip" right.
2. Title + subhead (instruction to power on the clip).
3. Center: animated concentric scan rings + an angle-mark grid behind
   them. A glass card sits on top showing the "found" device:
   icon, "Found" kicker, name, signal strength, green status dot.
4. Bottom CTA "Connect Sherpa S1 →" plus a "Pair manually" fallback.

**Components.** `IconChevR`, inline scan/ring SVG, inline device-glyph
SVG.

**Copy.** Headline locked. Body line ("hold the button until the ring
glows brass") is product-hardware-specific and should track whatever
the actual hardware does. "Step 2 of 4" implies a four-step onboarding
funnel (presumably welcome → permissions → pair → first knife) that is
**not fully designed**.

**States.**
- *Scanning, none found yet* — not designed. Today the screen
  immediately shows the device.
- *Found* (shown).
- *Multiple devices found* — not designed. Likely a list.
- *Permission denied* (BT off, location denied on Android) — not
  designed; flag.
- *Pairing in progress* (after CTA tap) — not designed; spinner state.
- *Pairing failed* — not designed.

**Interactions.**
- CTA → `03-home.html` (skips the actual pairing handshake).
- "Skip" → presumably also `03-home.html` (mock device); not designed.
- "Pair manually" — not designed.

**Data.** Discovered device descriptor: name, serial, RSSI. The
prototype shows `SN-A4F2 · −38 dBm`.

---

## 03 Home — `screens/03-home.html`

**Purpose.** The default landing screen post-onboarding. Two
priorities: *get me back into a session quickly* (hero card), and
*let me browse* (knife shortcuts, recent sessions).

**Layout.**
1. Device status row: connection dot + "Sherpa S1 · Connected", battery%.
2. Greeting block: time-of-day label ("Friday morning") + headline
   ("Ready when you are.").
3. **Hero "Continue" card** — steel-deep gradient. Pre-selects the
   most-recent or most-due knife. Shows: kicker with knife name,
   tolerance, big numeric target angle, last-pass copy ("4 days since
   last pass"), parchment "Start ▶" button.
4. "Your knives" — horizontal scrolling row of knife shortcut cards
   (photo, name, target angle, days since).
5. "Recent sessions" — list card, three rows: knife / date / strokes /
   duration / "% in band" pill.
6. `TabBar` with `active="home"`.

**Components.** `IconBattery`, `IconChevR`, `IconPlay`, `KnifePhoto`,
`TabBar`. Hero card is composed of plain Tailwind classes, not a
component.

**Copy.**
- "Friday morning" — generated from clock + locale.
- "Ready when you are." — locked greeting line.
- "Continue · Tojiro Petty 6\"" kicker — formatted from data.
- "Touch-up recommended." — heuristic copy from time-since-last-sharpen.
- All knife names and session dates are **placeholder data**.

**States.**
- *Default* (shown) — happy path with device connected and history.
- *Device disconnected* — status dot/copy needs design (red? amber?).
  Hero card "Start" should likely disable or change copy.
- *No knives yet* — first-run after pairing. Hero card has no knife to
  pre-select; needs an "Add your first knife" empty state. **Not
  designed.**
- *No sessions yet* — "Recent sessions" group should hide or show
  empty copy. **Not designed.**
- *Low battery* — currently just shows the percentage; threshold
  warning copy not designed.

**Interactions.**
- Hero card → `09-sharpen.html` (skips pre-session in prototype; in
  production this should go to `07-pre-session.html` then proceed).
- Knife shortcut → `05-knife-detail.html`.
- "See all" (knives) → `04-knives.html`.
- Session row → `10-summary.html` for that session.
- Scroll: vertical page scroll; the knife row scrolls horizontally.

**Data.**
- `device: { name, connected, batteryPct }`
- `knives[]: { id, name, target_angle, days_since_last_sharpened, photo }` — for shortcuts and hero pre-selection
- `recent_sessions[]: { id, knife_name, date_label, strokes, duration, in_band_pct }`

---

## 04 Knives — `screens/04-knives.html`

**Purpose.** Browse / manage the user's knife collection.

**Layout.**
1. Header: "Collection · 6" kicker, "Knives" headline, search button right.
2. Filter chips: All / Recent / Western / Japanese / Folding.
3. 2-column grid of knife cards. Each card: photo + optional "New"
   ribbon + overflow dot (top-right) / name / sub-text / footer with
   target angle and last-sharpened.
4. Full-width dashed "Add a knife" card spanning both columns.
5. `TabBar` with `active="knives"`.

**Components.** `IconSearch`, `IconMore`, `IconPlus`, `KnifePhoto`, `TabBar`.

**Copy.** Knife names / sub-text / "last sharpened" labels are
**placeholder data**. Filter chip labels are locked.

**States.**
- *Default* — collection populated.
- *Empty* — no knives yet. Show a single big "Add a knife" CTA. **Not
  designed**; the dashed card at the bottom of the grid is a hint of
  the visual language.
- *Filter with no matches* — not designed.
- *Search active* — search button has no expanded state designed.

**Interactions.**
- Knife card → `05-knife-detail.html`.
- Overflow dot → context menu (edit, archive, delete). **Not designed.**
- "New" ribbon — applied when a knife has zero sessions logged.
- "Add a knife" → `06-add-knife.html`.
- Filter chips — visual only in prototype.

**Data.**
- `knives[]: { id, name, sub_label, target_angle, last_sharpened_label, strokes_lifetime, photo, tone, is_new }`
- `tone: "default" | "muted"` — visual hint that the photo is
  unconfirmed / placeholder.

---

## 05 Knife detail — `screens/05-knife-detail.html`

**Purpose.** Single knife profile. Read-only view. Spec strip,
edge-condition trend, session log, and a CTA to start sharpening this
knife.

**Layout.**
1. Top bar: back / "Knife · 02" kicker / overflow dot.
2. Hero photo (large `KnifePhoto`).
3. Title block: knife name / sub-text / tag pills ("VG-10", "Double
   bevel", "Touch-up due").
4. **Spec strip** — 3-column card: Target angle / Lifetime strokes / Last.
5. **Edge condition** card — sparkline of edge "sharpness" decaying
   between sharpening events; brass dots mark sharpening passes.
6. **Session log** — list card of recent sessions for this knife
   (date / strokes / duration / Best ribbon / in-band pill).
7. CTA "Sharpen this knife" → pre-session.

**Components.** `IconChevL`, `IconMore`, `IconPlay`, `KnifePhoto`.
Sparkline is hand-rolled SVG inline.

**Copy.** Title and tag pills are placeholder data; "Touch-up due" is
heuristic. Footer caption "● 3 sharpening passes" is data-derived.

**States.**
- *Default* (shown).
- *No sessions yet* — sparkline has nothing to plot. Show "First
  session coming up" or hide chart card. **Not designed.**
- *Photo missing* — falls back to `KnifePhoto` placeholder (already
  the prototype's default).
- *Loading* — not designed.

**Interactions.**
- Back → `04-knives.html`.
- Overflow dot → edit / archive / delete menu. **Not designed.**
- "See all" (session log) → `11-history.html` (filtered to this knife;
  filter not implemented in prototype).
- Session row → `10-summary.html`.
- CTA → `07-pre-session.html`.

**Data.**
- `knife: { id, name, sub_label, target_angle, bevel_type, steel,
  purchased_date, photo, tags[], lifetime_strokes,
  last_sharpened_label }`
- `edge_condition_series: number[]` (synthetic in prototype — replace
  with real "edge quality" estimator if/when one exists; otherwise
  consider deferring this card to a later release)
- `sharpening_event_indices: number[]` (positions on the series)
- `recent_sessions[]: same shape as Home`

---

## 06 Add knife — `screens/06-add-knife.html`

**Purpose.** Create (or edit) a knife profile.

**Layout.**
1. Top bar: Cancel / "New knife · 1 of 1" kicker / Save (greyed when
   form invalid).
2. **Photo capture slot** — dashed-border card with camera icon,
   "Add a photo" + "Camera · Library · Skip" trail.
3. **Form card** — stacked rows: Name, Type (chip pills), Length, Steel.
4. **Target bevel angle hero** — large numeric, − / + steppers, preset
   pills (12, 15, 17.5, 20, 22, 25, 30°), bevel-type segmented control
   (Double / Single).
5. Notes card — optional free text.
6. CTA "Save knife".

**Components.** `IconChevL` (in cancel? actually back), `IconPlus`,
`IconCheck`. Local `FormRow` and `Stepper` (see `components.md`).

**Copy.**
- Form labels are locked.
- Sample values ("Tojiro Petty", "VG-10", `6.0″`) are placeholders.
- Notes example "Honyaki, watch the kissaki near the tip." is sample
  text and should be empty by default.

**States.**
- *Default — empty form, Save disabled.* Not yet visualized; the
  prototype shows a partly-filled form. The greyed "Save" colour
  (`text-ink-soft`) is the disabled treatment.
- *Editing existing knife* — same layout, header copy changes ("Edit
  knife"), Save active.
- *Validation error* — name required, angle within 5–40°. Inline error
  state **not designed**.
- *Saving* — not designed.

**Interactions.**
- Cancel → `04-knives.html`.
- Save → `04-knives.html`.
- − / + steppers nudge target angle by 0.5° (prototype: clamped 5–40,
  but pre-session uses 8–30 — pick one canonical range during port).
- Preset pills snap angle to that value.
- Bevel-type segment toggles "double" / "single"; the helper line
  reflects choice (e.g. inclusive angle for double bevels).
- Type chips: single-select.

**Data.**
- Output: `knife: { name, type, length_in, steel, target_angle,
  bevel_type: "double" | "single", notes, photo }`

---

## 07 Pre-session — `screens/07-pre-session.html`

**Purpose.** Confirm angle and grit progression for the upcoming
sharpening session. Last screen before going hands-on.

**Layout.**
1. Top bar: back / "New session" kicker.
2. **Knife card** — photo + name + meta + "Touch-up" steel pill +
   lifetime strokes. Read-only.
3. **Target angle stepper** — kicker + recommendation hint
   ("Recommended for Japanese · 15°"), card with − / numeric / +,
   below it a tick row (10° 15° 20° 25° 30°) highlighting the closest.
4. **Grit progression** — list card of grits (#400 / #1000 / #3000 /
   #8000), each with a checkbox, label, sub-text, and a small
   "position-on-the-scale" bar. Footer: "N stages selected · Est. M min".
5. CTA "Begin calibration".

**Components.** `IconChevL`, `IconChevR`, `IconPlus`, `IconCheck`,
`KnifePhoto`. Custom inline stepper (similar to `Stepper` on
06-add-knife — unify).

**Copy.**
- Recommendation line is heuristic from knife type.
- "Touch-up" pill driven by time-since-last-sharpened.
- Grit sub-text ("Repair edge", "Set bevel", "Refine", "Polish") is
  locked educational copy.

**States.**
- *Default* (shown).
- *No grits selected* — CTA should disable. **Not designed.**
- *Repair-edge profile* — when knife is very dull, default with #400
  enabled. Heuristic, not visualized as a different state.

**Interactions.**
- Back → `05-knife-detail.html`.
- − / + steppers nudge angle 0.5°, clamped 8–30.
- Tap a grit row toggles inclusion.
- CTA → `08-calibration.html`.

**Data.**
- `knife: { id, name, photo, steel, target_angle, last_sharpened_label, lifetime_strokes }`
- `grits[]: { id, label, sub, use, recommended_default }`

---

## 08 Calibration — `screens/08-calibration.html`

**Purpose.** Lock a baseline reading from the clip while the blade
sits flat on the stone — without this, live angle readings drift.

**Layout.**
1. Top bar: back / "● Calibrate" kicker (brass dot).
2. Title + body explaining what to do.
3. **Crosshair / level dial** — concentric circles, angle ticks,
   center "good" zone, a moving dot that the user has to settle into
   the middle. Hold-steady countdown overlays once stable.
4. Status pill / card at the bottom showing live tilt and gyro rate;
   when stable it switches to "Steady — locking baseline".
5. Help link "Watch the 30-second guide".

**Components.** `IconChevL`, `IconCheck`. Crosshair is hand-rolled SVG
animated by a `setInterval` driving sine + jitter.

**Copy.** Title and body locked instructional copy.

**States.**
- *Looking for level* — dot is dark, outer ring dashed, status copy
  "Looking for level".
- *Steady — locking baseline* — dot turns green, ring solid green
  tint, countdown numeral overlays the dial.
- *Done* — auto-advances to live sharpening (in prototype, the bottom
  card is a tappable link).
- *Sensor unavailable* — clip lost connection mid-calibrate. **Not
  designed.**
- *Cannot stabilize for 10s+* — show retry / help. **Not designed.**

**Interactions.**
- Status card → `09-sharpen.html` (in prototype any tap; in
  production, auto-advance after the stability hold succeeds).
- Help link — not designed past the affordance.

**Data.**
- Live: `tilt_deg` (signed), `gyro_hz`, `is_stable` (derived,
  `|tilt| < 0.6°` in prototype).

---

## 09 Sharpen — `screens/09-sharpen.html` (the centerpiece)

**Purpose.** The live sharpening view. The user is hands-on with a
blade; they should not have to read prose. Glanceable feedback only.

**Layout.**
1. Header: back / centered knife name + "#1000 grit · left side" /
   live status dot.
2. **Arc dial** — half-circle bevel-angle scale (5–35°), good-zone arc
   tinted green, target marker steel-deep, big needle that swings
   live. Color changes to red when out of band.
3. **Big numeric readout** overlaying the dial: live bevel value, °
   suffix, plus a status line ("IN BAND" / "TOO STEEP +1.4°" / "TOO
   SHALLOW −0.8°").
4. **Glance bar** — a row of vertical bars ("shallow" left → "steep"
   right) with a center peg at target. The lit bar shows the user
   where they currently are; bars between center and the lit bar
   light up as a "trail" if out of band. Designed to be readable in
   peripheral vision while looking at the knife.
5. Stats row card: Target / Strokes / Time.
6. Action row: Pause (primary, ink) and End (parchment, error-text).

**Components.** `IconChevL`, `IconPause`. The dial, readout, and
glance bar are bespoke — see `translation-notes.md` for porting.

**Copy.** All locked or formatted from data. "IN BAND" / "TOO STEEP"
/ "TOO SHALLOW" are the three live states. Verb tense intentional —
imperative-adjacent, easy to glance.

**States.**
- *In band* — needle and lit bar are `--signal-good`, readout is ink,
  status text is green "IN BAND".
- *Out of band, too steep* — needle and lit bar are `--signal-bad`,
  readout is red, status text is red "TOO STEEP +N.N°".
- *Out of band, too shallow* — same as above but "TOO SHALLOW".
- *Paused* — Pause becomes Resume; the dial freezes; the user is
  expected to flip the knife or change grit. **Not designed.**
- *Lost connection mid-session* — needle holds last-known, dim
  treatment, banner. **Not designed.** Critical to design.
- *Side switch* (left/right) — header subtext flips; otherwise same
  layout. Currently hardcoded to "left side".
- *Grit change mid-session* — header subtext changes. Should likely
  show a brief overlay confirming the new grit. **Not designed.**

**Interactions.**
- Back / End → `10-summary.html`.
- Pause → state change (not designed).
- The screen should request OS keep-awake while active. The setting
  `Keep screen awake` on 12-settings governs this.

**Data.** Live.
- `live_bevel_deg` (float, ~10 Hz from the clip)
- `target_deg`, `tolerance_deg` (from session config)
- `strokes` (count, incremented by some on-device heuristic — TBD)
- `elapsed_sec`
- `current_grit_label`, `current_side: "left" | "right"`
- `device_connected: bool`

See `translation-notes.md` for animation and binding considerations.

---

## 10 Summary — `screens/10-summary.html`

**Purpose.** Post-session recap. Celebrate the win, surface the data,
let the user share or annotate.

**Layout.**
1. Top row: back / "Session complete" kicker / share icon.
2. Knife header — small photo + name + "Today · 7:42 AM · 11:42".
3. **Hero score card** — big "Time in band %" number, supportive
   sentence, sparkline of bevel-over-time vs the green tolerance band.
   Personal-best ribbon (brass) when applicable, top-right.
4. Stats grid (3 cells): Strokes / Avg dev / Max dev.
5. "By grit" list card — per-grit progress bar + strokes + % in band.
6. Footer actions: Add note (secondary), Done (primary).

**Components.** `IconChevL`, `IconArrowDR`, `IconCheck`, `KnifePhoto`.
Sparkline is hand-rolled SVG.

**Copy.**
- "Personal best" appears only when this session is in fact the best
  for that knife. Heuristic: highest `% in band` to date.
- Supportive sentence is heuristic; today the prototype hardcodes
  "your steadiest pass on this blade." Have a small library of
  variants keyed off the data (improvement, consistency, etc.).

**States.**
- *Personal best* — brass ribbon shows.
- *Normal session* — no ribbon.
- *Below threshold session* — needs a different supportive line and
  maybe a "what to try next" hint. **Not designed.**
- *Aborted very early* (< 30s, < 10 strokes) — should this even reach
  Summary? Probably not. Decision needed.
- *Loading* — never; data is local at end-of-session.

**Interactions.**
- Back → `09-sharpen.html` (effectively "review the session"; in
  practice the back stack should pop straight to Home).
- Share icon → system share sheet. **Not designed.**
- "Add note" → text input modal. **Not designed.**
- "Done" → `03-home.html`.

**Data.**
- `session: { id, knife: {...}, date_label, time_label, duration,
  in_band_pct, strokes, avg_dev, max_dev, is_personal_best }`
- `bevel_series: number[]` — sampled bevel reading over the session
  (this is the source of the sparkline; on the order of 100 samples).
- `target_deg`, `tolerance_deg`.
- `grit_breakdown[]: { label, strokes, in_band_pct }`.

---

## 11 History — `screens/11-history.html`

**Purpose.** The full sessions log, organized by date. The History tab.

**Layout.**
1. Header: kicker ("84 days · 13 sessions") + "History" headline.
2. **Activity heatmap** card — 12×7 grid of cells, color = activity
   intensity. Legend "less ◯◯◯◯ more". Date range Feb 12 → today.
3. Filter chips (All knives / This month / Personal bests / Western).
4. **Grouped session log** — sections like "This week", "Last week",
   "April", each with a totals subhead and a list card of sessions.
   Each session row: knife name + optional Best ribbon / time / strokes
   / duration / "% in band" pill.
5. `TabBar` with `active="history"`.

**Components.** `IconChevR`, `TabBar`. Heatmap is a CSS grid of
1×1-aspect cells; coloring is token-driven.

**Copy.** Locked: "Practice rhythm" kicker, legend "less / more".
Group headings derived from dates ("This week", "April").

**States.**
- *Default* — populated.
- *No sessions in last 12 weeks* — heatmap all hairline-grey, list
  empty. **Not designed.**
- *No sessions ever* — show "Your first session is waiting" with a
  CTA back to a knife / pre-session. **Not designed.**
- *Filter with no matches* — not designed.

**Interactions.**
- Session row → `10-summary.html` for that session.
- Filter chips — visual only in prototype; should filter the list.
- Heatmap cells — not interactive in prototype; consider a tap that
  scrolls the list to that day.

**Data.**
- `heatmap_cells[]: { date, intensity: 0|1|2|3 }` (84 cells = 12 wk).
- `groups[]: { heading, total_summary, sessions[] }` where `sessions`
  share the same shape as on Home / knife detail, with
  `time` (e.g. "Today · 7:42 AM"), `knife_name`, `in_band_pct`,
  `strokes`, `dur`, `best`.

---

## 12 Settings — `screens/12-settings.html`

**Purpose.** Account, device, preferences. Settings tab.

**Layout.**
1. Header: "Account" kicker + "Settings" headline.
2. **Profile card** — initials avatar (gradient steel), name, level
   line ("Apprentice · 14 sessions logged"), brass "L2" tag.
3. **Device card** — Bluetooth icon, name "Sherpa Mark I", connected
   line, battery %; second row: "Recalibrate device →".
4. Grouped lists (`SettingsGroup`):
   - **Sharpening** — units, live-view metaphor, voice, haptics,
     keep-screen-awake.
   - **Reminders** — touch-up reminders + cadence, weekly recap.
   - **Data** — export, Apple Health, backup.
   - **About** — help, feedback, privacy.
5. Version footer line.
6. `TabBar` with `active="settings"`.

**Components.** `IconBluetooth`, `IconChevR`, `TabBar`. Local
`Switch` and `SettingsGroup` (see `components.md`).

**Copy.** Row labels locked. Hint text under rows ("What you see
during sessions", "Notify when a knife is overdue") is locked.

**States.**
- *Default* (shown).
- *Device disconnected* — "Connected" line should swap to a
  reconnect affordance. **Not designed.**
- *Not signed in* — profile card should be a sign-in CTA. **Not
  designed**, see Onboarding "Sign in".
- *No subscription / paywalled features* — none designed in this
  pass; flag if monetization arrives.

**Interactions.**
- Each toggle row should toggle the underlying setting. (Prototype
  does not actually toggle.)
- Each "select" row should open a chooser. **Pickers not designed.**
- Each "nav" row pushes a sub-screen. **Sub-screens not designed.**
- "Recalibrate device" → `08-calibration.html` (skip-the-session
  variant; same screen).

**Data.**
- `user: { name, initials, level_label, level_tag, sessions_logged }`
- `device: { name, connected, firmware, battery_pct }`
- `settings: { angle_units, live_view_metaphor, voice_coaching,
  haptic_oob, keep_awake, touchup_reminders, cadence,
  weekly_recap }`
- `integrations: { health_connected, backup_target }`
- `app_meta: { version, build }`
