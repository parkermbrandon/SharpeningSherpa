# Translation notes — for Claude Code

Specifically for the developer / Claude Code session translating this
prototype into native (SwiftUI / React Native / Flutter). Read this
*after* the others — it assumes you've seen the screens, components,
and tokens.

## TL;DR

- The prototype is web. **Do not port `ui.jsx` line-for-line.** Use
  it for contracts; rebuild components in your target framework.
- Most screens are layout-translatable in a straight line. **The
  live sharpening view (09) is not** — it's coupled to real-time BLE
  data and animated SVG, and must be rebuilt against actual hardware.
- Several screens have layout that "works" in the prototype only
  because every screen is rendered into a fixed 402×874 iOS frame.
  In native you'll need real safe-area / responsive handling.
- A handful of components are deliberately incomplete — see "Known
  gaps" at the bottom.

## Layout-translatable vs must-rebuild

### Straight translation (mostly)

These screens are static layouts with no real-time data. Their JSX is
a fair guide to the visual structure; translate Tailwind classes to
your framework's styling and bind the data fields listed in
`screens.md`.

- **01 Onboarding** — pure static, modulo the multi-page-intro question
  (see screens.md).
- **03 Home** — translate as-is. The hero card *visual* is steel
  gradient; the layout is plain stack.
- **04 Knives** — 2-column collection grid. Trivial.
- **05 Knife detail** — sparkline is the only non-trivial piece;
  feed it real edge-quality data (or hide the card if you don't have
  that signal yet — it's an experimental metric).
- **06 Add knife** — form. Re-skin the prototype's "fake values" as
  real text inputs / pickers. The bevel-type segmented control and
  preset chips are straightforward.
- **07 Pre-session** — same family as Add knife. Stepper + checklist.
- **10 Summary** — sparkline is real data here (bevel angle vs time
  for the just-completed session). Otherwise plain.
- **11 History** — heatmap is a CSS grid in the prototype; in native,
  use whatever calendar / grid primitive is idiomatic. Keep it
  token-driven (3 intensity levels + empty).
- **12 Settings** — replace the visual `Switch` and toggle rows with
  your platform's native form components (iOS UISwitch / Android
  MaterialSwitch). Don't recreate the visual switch from scratch —
  use the system one and trust the platform's accessibility wiring.

### Must rebuild against real data / hardware

- **02 Pairing.** The "scan rings" animation is decoration; the real
  work is the BLE pairing handshake. Use the platform's BLE manager
  (CoreBluetooth on iOS, react-native-ble-plx, etc.). Keep the
  decorative scan rings *only if* the pairing flow has time to wait
  for them — if the device shows up in 200ms, the rings disappear
  before they meaningfully animate. Likely simplify.
- **08 Calibration.** The dot is currently driven by `setInterval` +
  `Math.sin`. Replace with the real gyro stream from the clip (200 Hz
  per the prototype copy). The "stable for 3 seconds" UI is real
  product behavior — implement it as a debounced state machine, not
  another timer. The countdown numeral pops in only when stable; if
  the user wobbles, it disappears immediately.
- **09 Sharpen** — *the* screen that doesn't survive translation.
  Details below.
- The brass "Personal best" detection on **10 Summary** depends on
  having historical data to compare against. Wire it to a real
  best-so-far query, not the prototype's `is_best: true` flag.

## The live sharpening view (09) — special handling

The single most important screen, and the most prototype-y. Read this
section carefully.

**What's animated.**
- The needle on the arc dial. Position is `(reading - target) / range`
  mapped to an angle on a half-circle.
- The "lit bar" position on the glance bar.
- Big numeric readout.
- Color of needle / lit bar / readout: green when in band, red when out.
- Status text "IN BAND" / "TOO STEEP +N.N°" / "TOO SHALLOW −N.N°".

**Source of truth.** A live stream of `bevel_angle_deg` from the
clip. The prototype simulates this with a sine + jitter; replace with
the real BLE characteristic. Sample rate is whatever the hardware
provides — assume ~10–30 Hz for the visual, regardless of underlying
gyro rate.

**Smoothing.** Don't just bind the raw reading to the needle — it'll
twitch. Use a one-pole low-pass filter (alpha ≈ 0.3 at 20 Hz) on the
displayed value while keeping the *band-status* (in/out) on the raw
reading so the user gets fast color feedback without visual noise.
This is design intent — the prototype's `Math.sin(Date.now()/700)`
is already pre-smoothed, which is why it looks calm.

**Transitions.** Color changes (in-band ↔ out-of-band) should
animate over ~120ms — fast enough to feel responsive, slow enough to
not strobe at the band boundary. The prototype uses 90ms on the
glance-bar background; honor that.

**SVG → native equivalents.**
- Arc dial: a custom-drawn view. SwiftUI: `Shape` + `Path` with
  `addArc`. Flutter: `CustomPainter`. RN: `react-native-svg` if you
  must, but a custom drawing surface is faster.
- Glance bar: row of bars with animated height + color.
  Trivial in any framework.
- The "halo glow" on the lit bar (`shadow-good-glow` etc.) is a CSS
  `box-shadow`. Native equivalents: SwiftUI `.shadow(color:radius:)`,
  Flutter `BoxShadow`, RN — the shadows are platform-specific and
  imprecise; if it doesn't render right, drop it on Android, keep on
  iOS.

**Keep-screen-awake.** The Sharpen screen must request the OS keep
the screen awake while active. Wired to the "Keep screen awake"
setting on 12-settings. Drop it on pause / end / nav-away.

**Stay connected mid-session.** Lost connection on Sharpen needs a
designed treatment that does not exist yet (see screens.md). Block on
this with the design team before shipping a session UI in real users'
hands.

## iOS / Android assumptions baked into the design

The prototype is iOS-shaped. Things you'll need to revisit on Android:

- **The fixed iOS frame.** Every screen renders into 402×874 (iPhone
  15 Pro logical size). Throw away the `IOSDevice` wrapper entirely
  and use real safe-area insets (`safeAreaInset` on iOS, padding for
  the status bar / nav bar on Android).
- **Status bar variant.** Some screens pass
  `statusVariant="dark"` / `indicatorVariant="dark"` to `IOSDevice`
  (e.g. Knives, Knife detail, Add knife, Pre-session, Calibration,
  Sharpen). On a parchment background you want dark status-bar
  content; on the steel-deep Pairing screen you want light. Mirror
  this in your platform's status-bar API.
- **Tab bar.** The `TabBar` is a custom view with translucent
  parchment + heavy backdrop blur. iOS users expect `UITabBar` /
  SwiftUI `TabView` with the system blur ("ultraThinMaterial" tinted
  warm). Android: a `NavigationBar` (Material 3) with a custom
  background. Don't reproduce the web blur with an actual blur view
  on Android — fall back to a solid parchment color at 96% opacity.
- **Back chevrons.** Several screens use a circular `bg-surface`
  back button (`<-`) at top-left. On iOS, this should defer to the
  system back gesture — keep the visual button but ensure the swipe
  works. On Android, the system back button must replace it.
- **Sheets vs full-screen.** See `flow.md` — modal vs push is
  important. iOS modals slide up, Android uses bottom sheets or
  full-screen depending on density. Both are fine; just don't push
  modals as full-screen.
- **Type system fonts.** `Geist` / `Geist Mono` aren't on either OS
  by default. See `tokens.md` — bundle the fonts or substitute with
  the per-platform fallbacks.
- **Haptics.** The "Haptic out-of-band cue" setting should fire a
  short impact on the band-boundary crossing during Sharpen. iOS:
  `UIImpactFeedbackGenerator(style: .light)`. Android: `VibrationEffect`
  ~10ms. Debounce so a wobble doesn't rattle.
- **Voice coaching.** A real feature, not designed in detail. iOS:
  AVSpeechSynthesizer. Android: TextToSpeech. Plan for short, calm
  utterances ("steeper", "shallower", "good") on band crossings.

## Web-specific patterns to redo natively

`ui.jsx` and the screens use a number of web idioms that don't
translate directly:

### Tailwind backdrop-blur

`backdrop-blur-tab` is a CSS `backdrop-filter`. The closest native
analog:
- iOS: `.background(.ultraThinMaterial.tintedWith(.parchment))` or
  the equivalent UIKit blur effect.
- Android: there is no equivalent on most devices; ship a solid
  `app-glass` color (already 92% opaque) without the blur.
- React Native: `@react-native-community/blur` works on iOS,
  inconsistent on Android.

### CSS-only patterns

- The `bg-stripes` 135° repeating-linear-gradient on `KnifePhoto` →
  draw with a custom paint or use a tiled image. SVG is also fine.
- The hero-card gradient (`bg-steel-card`) → standard linear gradient
  in any native framework.
- The "hairline" 1px ink-alpha border → use the platform's hairline
  primitive (`UIView` 1px / Flutter `Divider` / Compose `Divider`).
- Numeric tabular feature `font-feature-settings: "tnum" 1, "ss01"
  1` → in native, set the font feature on the typography style.
  iOS: `Font.monospacedDigit()`. Android: `TextStyle(fontFeatureSettings = "tnum")`.
  Without this, the live sharpening readout will jitter as digits
  change width.

### Inline SVG charts

The sparklines on 05-knife-detail and 10-summary, the heatmap on
11-history, and the arc dial on 09-sharpen are hand-rolled SVG. In
native:
- Sparklines: `Path` + `addLine` / `cubicTo`. Or a charting library.
- Heatmap: a grid of colored cells. Trivial.
- Arc dial: see "Live sharpening view" above.

### Anchor navigation

Every internal link in the prototype is `<a href="...html">`. They
mean "navigate forward" and the back chevrons reverse. Replace with
your navigation primitive; honor the modal-vs-push rules from
`flow.md`.

### `setInterval`-driven animations

Several screens (02 Pairing, 08 Calibration, 09 Sharpen) use
`setInterval` to drive animation. **None of these are real product
behavior.** They're stand-ins for live data streams (BLE) or for the
mere existence of an animation. Do not literally port the intervals —
bind to the real data stream (or, for the pairing decoration, the
platform's animation scheduler).

## Components / screens deliberately incomplete

A consolidated list of what's missing across the prototype, drawn from
`screens.md`. These need either follow-up design or sensible defaults
during the port. Bring them up before you ship.

| Area | What's missing |
|---|---|
| Onboarding | Pages 2 and 3 of the implied 3-page intro. The Sign-in path. |
| Pairing | Empty-scan, scanning state, multi-device list, permission-denied, in-progress, failed-pair. |
| Pairing → Home | A "Step 3 / 4" intermediate (permissions and first-knife) implied by "Step 2 of 4". |
| Home | First-run empty state (no knives), no-recent-sessions state, low-battery treatment, device-disconnected treatment. |
| Knives | Empty state (no knives), filter-with-no-matches, search expanded, overflow context menu. |
| Knife detail | No-sessions state, edit / archive / delete affordances. |
| Add knife | Validation errors, saving state, edit-existing-knife header copy. |
| Pre-session | Zero-grits-selected state (CTA disabled). |
| Calibration | Sensor-unavailable, can't-stabilize-after-Ns, recalibrate-from-Settings return path. |
| Sharpen | **Paused state (critical).** Lost-connection (critical). Side-switch overlay. Grit-change overlay. |
| Summary | Below-threshold session copy, very-short-session handling, share sheet, add-note modal. |
| History | Empty (12-week empty), no-matching-filter, heatmap-cell tap behavior, knife-filtered list when arriving from "See all" on knife detail. |
| Settings | Picker sheets for "select" rows, sub-screens for "nav" rows, account screen, device-detail screen, signed-out state. |
| Across the app | Pressed / hover states on tappable cards, disabled-button state, loading states (any async surface), error banners. |

## A note on `StatusPill`

`ui.jsx` exports a `StatusPill` component that no screen actually uses.
Every existing pill (in-band %, "Touch-up", "Best", "L2") rolls its
own classes inline. During the port, you have two choices:

1. **Adopt** `StatusPill` as the canonical pill. Replace inline pills
   with the component, parameterized by `tone`. Cleaner, easier to
   evolve.
2. **Drop** it. The inline pills are doing per-screen variant work
   (some pills carry icons, some have monospace numerals, some have
   uppercase labels) that the current `StatusPill` doesn't model.

Recommended: option 1, but extend `StatusPill` with `icon`, `mono`,
and `uppercase` props so it can absorb every existing variant. This
is a port-time consolidation, not a feature.
