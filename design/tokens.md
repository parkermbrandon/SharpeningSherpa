# Tokens

Companion to `tokens.css` and `tailwind.config.js`. The CSS file holds
raw values; Tailwind config maps them onto utility names. This document
describes **semantic intent** — what each token is for, when *not* to
use it, and what to do about dark mode (spoiler: deferred).

Use this as the rulebook when choosing tokens during the port. If you
find yourself wanting a value that isn't here, reach for the closest
existing token before adding a new one — the system is intentionally
small.

## Color

The palette is divided into five semantic families: **surfaces** (warm
parchment), **ink** (text and borders), **steel** (the data accent),
**brass** (a craft-tier moment), and **signal** (good / warn / bad).

### Surfaces

A warm parchment family. Order from "deepest behind" to "frontmost":

| Token | Use for | Avoid for |
|---|---|---|
| `--bg-canvas` | The phone-frame backdrop only — what shows behind / around the app on the prototype index. In native this is moot (no canvas around the app). | App content backgrounds. |
| `--bg-app` | Default screen background for content screens. | Hero cards, anywhere meant to feel "lifted". |
| `--bg-app-2` | Sub-app background, slightly cooler. Used as a doc-level fallback in the prototype. | The same as `--bg-app`; rarely worth distinguishing. Prefer `--bg-app`. |
| `--surface` | Cards, list backgrounds, anywhere a surface needs to read as "lifted". | Page backgrounds. |
| `--surface-sunk` | Inset wells, the steppers' button background, photo placeholder fallback. | Cards. The contrast against `--bg-app` is intentionally subtle. |

`parchment` (and its alpha variants `parchment-85`, `-70`, …, `-16`) is
**inverse** — it's the foreground when set on a steel-deep card.
Used inside the Home hero card and 02 Pairing. Don't use on
`--bg-app`; the contrast is wrong.

### Ink

Text and borders.

| Token | Use for | Avoid for |
|---|---|---|
| `--ink` | Primary text, the most important headline numerals. | Decoration; long body paragraphs (use `--ink-2` for slightly less weight). |
| `--ink-2` | Body text, secondary headlines. | Captions / metadata (too heavy). |
| `--ink-muted` | Captions, kicker labels, subtext on cards. | Anything someone needs to read fluently. |
| `--ink-soft` | Tertiary metadata, disabled-looking accents, ticks/labels on charts. | Body text. |

`--hairline` and `--hairline-2` are alpha-ink borders. Default to
`--hairline` (8% ink) for ordinary card borders and row separators.
`--hairline-2` (14%) is for emphasis — dashed empty-state borders, the
"Add a knife" card, segmented-control outline.

The numbered ink alphas (`--ink-04` through `--ink-55`, exposed as
`ink-04` … `ink-55` in Tailwind) exist as fillers for backgrounds and
glows. Use sparingly — most semantic needs are covered by named
tokens above.

### Steel — the primary data accent

`--steel`, `--steel-deep`, `--steel-darker`, `--steel-tint`. This is
the brand's "primary" color, but its job is **data**, not chrome. The
biggest visual moments — the Home hero card, the calibration "found"
card on Pairing, the live arc-dial target marker, sparklines, and
"target angle" numerals — all sit on this family.

| Token | Use for | Avoid for |
|---|---|---|
| `--steel` | Sparkline strokes, secondary data emphasis, heatmap mid-intensity. | Buttons. |
| `--steel-deep` | The numeric target angle on every screen. Active tab text. The hero card gradient (top stop). The calibration "Steady" supporting text. | Body copy. |
| `--steel-darker` | Hero-card gradient (bottom stop). Pressed-state for parchment buttons. | Anywhere on `--bg-app`. |
| `--steel-tint` | The "Touch-up" pill background. Soft chip backgrounds, e.g. the avatar gradient. | Big surfaces (too cold). |

Don't use steel for "good / done / success" — that's `--signal-good`.
Steel means *target / measurement / data*.

### Brass — the craft moment

`--brass`, `--brass-tint`, `--brass-tint-ring`, `--brass-ink`,
`--brass-ink-soft`. Reserved for **moments worth marking**: the
logomark, milestone ribbons (Personal best, the L2 level tag), the
"sharpening pass" dots on the edge-condition sparkline, the brass dot
in the Calibrate kicker.

| Token | Use for | Avoid for |
|---|---|---|
| `--brass` | Milestones, the "Best" ribbon, the logomark stroke, sharpening-pass markers. | Default actions. |
| `--brass-tint` | Background of milestone pills. | Card backgrounds. |
| `--brass-ink` / `--brass-ink-soft` | Text on a brass field, if needed. Not currently used. | Body copy. |

**Rule of thumb:** if more than one or two brass elements are on the
same screen, you're using it wrong. It is a punctuation mark. The
Summary screen earns two (ribbon + the page kicker), and that's the
upper bound.

### Signal — good / warn / bad

| Token | Use for | Avoid for |
|---|---|---|
| `--signal-good` | The user is in the target band on the live view. The dot/needle when in band. ✓-style confirmations. Heatmap "active" (history). | Branding. Default success states elsewhere. |
| `--signal-good-tint` | The good-zone arc on the live dial. The tolerance band rectangle on summary sparkline. "In band" pills. | Long surfaces (washes out). |
| `--signal-warn` | "Below 85% in band" badges; near-misses; "Cadence" overdue. | Errors. |
| `--signal-bad` | The needle and lit bar on Sharpen when out of band. The "End" button text on Sharpen. Error labels. | Decorative red. Disabled states. |

The `good-tint-40`, `good-tint-22`, `good-halo`, `good-glow`,
`bad-tint-32`, `bad-glow`, `warn-tint` alphas exist for the live
view's halo / trail effects. They are tuned to look right on
parchment and on a steel-deep card; if you change the surface they sit
on, retest.

`signal-good` is **only** for the live-feedback band semantics. Don't
use it for "saved" / "done" toasts in the rest of the app — those
should use ink primary or steel.

### `app-glass`

`rgba(246,242,234,0.92)` — the tab-bar background. Pair with the
`backdrop-blur-tab` (14px) blur. See translation notes for native
equivalents.

## Typography

Two families, both pinned via Google Fonts in the prototype:

- `--font-ui` → `"Geist"` (with iOS / system fallbacks).
- `--font-mono` → `"Geist Mono"` (with `JetBrains Mono`, `ui-monospace`).

`Geist` is unlikely to be available on-device by default. In the port,
either bundle the font or substitute. Recommended fallbacks:

- iOS: `SF Pro` (UI), `SF Mono` (monospace).
- Android: `Inter` (UI), `JetBrains Mono` (monospace).

The mono face is **load-bearing** — every numeric readout in the app
uses it for the steady-rhythm "instrument readout" feel, with `tnum`
(tabular numerals) and `ss01` (stylistic set) features enabled. Do
**not** substitute it with a proportional font. If you can't ship Geist
Mono, ship JetBrains Mono.

### Type scale

The scale is intentionally fine-grained. Every numeric size used in
the app has a name; **don't introduce arbitrary sizes**.

| Token (Tailwind class) | Use |
|---|---|
| `meta` (9px), `meta-2` (9.5px), `meta-lg` (10px) | Smallest labels — chart axes, legend keys, version footer. Always uppercased + tracked. |
| `kicker-sm` (10.5px), `label` (11px), `kicker` (11.5px) | Section kickers, form labels, pill text. Always uppercased except `label` which is sometimes mixed case. |
| `caption` (12px), `tab` (12.5px) | Captions, tab-bar labels, tertiary metadata. |
| `body-sm` (13px), `body-2` (13.5px), `body` (14px) | Body text, list-row primary. |
| `btn` (14.5px) | Button labels. |
| `body-lg` (15px), `body-xl` (16px) | Hero body, card primary text. |
| `h3` (17px) | Card titles. |
| `h2` (22px), `h2-lg` (24px), `h2-xl` (26px) | Screen titles inside content. |
| `num-md` (28px) | Mid-size numeric readouts. |
| `h1` (30px), `h1-lg` (36px) | Top-level screen titles. |
| `num-lg` (48px) | Big numeric (e.g. summary `%`). |
| `display` (56px) | Hero numeric (Calibration countdown, Pre-session angle). |
| `num-2xl` (64px) | Hero card target angle. |
| `display-lg` (78px) | Time-in-band % on Summary; live bevel readout on Sharpen (which uses inline 76px — close enough). |

When in doubt, drop down a step rather than inventing a new size.

### Tracking

Type tracking tokens cluster around two axes:

- **Uppercase kickers** open up: `tracking-kicker` (.10em),
  `tracking-kicker-tight` (.07em), `tracking-kicker-wide` (.13em),
  `tracking-kicker-xl` (.16em). Use depending on label length —
  longer labels get tighter tracking.
- **Display headlines and numerals** tighten:
  `tracking-tight-1` (-.015em), `tracking-tight-2` (-.025em),
  `tracking-tight-3` (-.04em), `tracking-display` (-.04em),
  `tracking-display-lg` (-.06em).

Apply `tracking-tight-2` to most h1/h2; reserve `display-lg` for the
biggest numeric readouts.

## Spacing

Tailwind's default spacing scale is in play; the project adds four
custom values to fill gaps:

| Token | Px | Use |
|---|---|---|
| `4.5` | 18 | Standard left/right gutter on cards (between content and `--bg-app`). |
| `5.5` | 22 | Standard left/right gutter on screen content. Section kickers, headlines. |
| `13` | 52 | Avatar / device-icon size. |
| `14.5` | 58 | (Reserved; not heavily used.) |

The pattern across screens is **22px gutter for headers/kickers, 18px
gutter for cards, 16px (Tailwind's default `4`) for tight lists**.
Stick to that.

## Radii

| Token | Px | Use |
|---|---|---|
| `tight` | 4 | Heatmap cells, the smallest "Best" pill rectangles. |
| `sm-2` | 10 | Smallest knife thumbnails. |
| `md-2` | 12 | Photo within knife shortcut card; Bluetooth icon tile. |
| `lg-2` | 14 | Generic card with a smaller surface (e.g. status card on Calibration). |
| `xl-2` | 16 | The compact onboarding promise card. |
| `2xl-2` | 18 | **The default card radius across the app.** |
| `4xl` | 22 | Hero cards: Home Continue card, Add-knife angle hero, Summary score card. |

Reach for `2xl-2` first. Hero cards earn `4xl`. Smaller pieces step
down through the scale; don't introduce new values.

## Shadows

Shadow tokens are tuned to look right on parchment.

| Token | Use |
|---|---|
| `shadow-btn` | Black-ink CTAs at the bottom of every screen. |
| `shadow-hero` | The Onboarding "Begin" CTA — slightly heavier than `btn`. |
| `shadow-steel-card` | The Home "Continue" hero card. Steel-tinted drop shadow + a faint highlight inset. |
| `shadow-on-steel-btn` | The parchment "Start" button sitting on the steel-deep card. |
| `shadow-good-glow` | The lit bar on Sharpen when in band (16px green halo). |
| `shadow-bad-glow` | Same, when out of band (16px red halo). |
| `shadow-good-halo` | Connection / "active" status dots. A 4px green ring. |
| `shadow-brass-halo` | Reserved for milestone moments; not currently used in screens. |
| `shadow-photo-edge` | The 1px inset border on `KnifePhoto` placeholders. |
| `shadow-thumb` | The toggle thumb on Settings. Tiny, dark. |

If you need a shadow not on this list, you almost certainly want one
of the existing ones with adjusted alpha. Don't introduce new
shadows without a design conversation.

## Background images

| Token | Use |
|---|---|
| `bg-steel-card` | The 170° steel-deep gradient. Used by the Home hero card, the Pairing screen background, and (visually echoed) the device-icon tiles in Settings. |
| `bg-stripes` | The 6/14px diagonal stripes used inside `KnifePhoto` and the Add-knife photo dropzone. |

Both are mood elements; don't apply them to ordinary surfaces.

## Backdrop blur

| Token | Use |
|---|---|
| `backdrop-blur-tab` | 14px blur. Only on the `TabBar`. |

Combined with `bg-app-glass` as the tab-bar background.

## Dark mode

**Deferred — not designed.** No screen has been audited in dark mode,
no token in `tokens.css` has a dark variant, and the `parchment`
inverse family is the only foreground-on-dark color we have.

When dark mode is taken up:
- Surfaces should map to a *warm dark* (think dim brown/black, not
  pure neutral) so the parchment-vs-dark feel is preserved.
- Steel-deep should *darken less* than surfaces — its job as a hero
  card means it has to remain distinguishable as a "lifted" surface.
- Signal good / bad will need slightly desaturated variants — the
  current `--signal-bad` glows too hot on dark.
- Brass should *not* be remapped; brass on dark already reads as
  candlelight, which is what we want.

For the first port, ship light-mode-only and lock dark behind a
feature flag. Don't try to derive dark from the existing tokens
mechanically — the result will look wrong.
