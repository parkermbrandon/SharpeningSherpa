# Components

Inventory of UI primitives. The exported set lives in `ui.jsx` and is
attached to `window` so each per-screen Babel script can use them
without imports. A few primitives are defined inline inside specific
screens — those are listed at the bottom under "Inline-only".

For each component below: contract first, then where it's used and how
it behaves. The JSX in `ui.jsx` is short — read it directly for markup.

## Exported from `ui.jsx`

### `Icon`

Base wrapper for every iconographic glyph in the app. 24×24 viewBox,
`fill="none"`, `stroke="currentColor"`, round caps and joins. The icon
inherits color from its parent's `color` (or Tailwind `text-*`).

| Prop | Type | Default | Notes |
|---|---|---|---|
| `children` | SVG paths | — | The actual glyph content |
| `size` | number | `22` | Width and height in px |
| `className` | string | `""` | Forwarded to the `<svg>` |
| `sw` | number | `1.6` | Stroke width. Active/emphasized icons bump to 1.7–2.4 |

States: color is whatever the parent dictates. There is no built-in
disabled / pressed treatment — opacity or color change is applied by
the calling site.

Used by every screen.

### Icon glyphs

Concrete icons that wrap `Icon`. All share `Icon`'s contract; only the
inner paths differ. Stroke-based unless noted.

| Name | Glyph | Notes |
|---|---|---|
| `IconBluetooth` | BT mark | Status / pairing |
| `IconBattery` | horizontal cell + tip | Has a filled inner rect to suggest level — not data-bound; same shape regardless of charge |
| `IconPlus` | + | Add / increment |
| `IconChevR` / `IconChevL` | chevron right / left | Forward / back nav |
| `IconSearch` | magnifier | Header search |
| `IconHome`, `IconKnife`, `IconClock`, `IconGear` | tab icons | Used by `TabBar` |
| `IconMore` | ⋯ | Three filled dots, overflow menu |
| `IconPlay`, `IconPause`, `IconStop` | media | Filled shapes (no stroke) |
| `IconCheck` | ✓ | Confirmation |
| `IconArrowDR` | arrow ↘ + L-bracket | Used as "share / send out" on summary |

Used: every screen. The active tab in `TabBar` uses `sw={1.9}` instead
of `1.6` to feel slightly heavier.

### `KnifePhoto`

Diagonal-striped placeholder that stands in for a knife photograph.
Quietly labelled in monospace bottom-left. **Not** an `<img>` slot — it
is the design system's deliberate way to render "photo goes here"
without inventing photography. In production this becomes a real image
view whose fallback is this striped panel.

| Prop | Type | Default | Notes |
|---|---|---|---|
| `label` | string | `"PHOTO"` | Bottom-left tag, uppercased monospace |
| `height` | number | `120` | Px |
| `radius` | string (Tailwind class) | `"rounded-lg-2"` | Pass any of the radius tokens; `screens/04-knives.html` and others sometimes pass a numeric `radius={12}` which is a known inconsistency the React code silently treats as a className — fix in port |
| `tone` | `"default" \| "muted"` | `"default"` | `"muted"` swaps the surface to `bg-canvas` for not-yet-shot frames |

States: visual only — no interactive states.

Used by: 03-home, 04-knives, 05-knife-detail, 07-pre-session, 10-summary.

### `StatusPill`

Small pill chip. Tone-driven palette. **Currently exported but unused**
by any screen — every existing pill rolls its own classes. Either
adopt it across screens during the port, or drop it. Behavior described
here for completeness.

| Prop | Type | Default | Notes |
|---|---|---|---|
| `children` | node | — | Pill content (text + optional inline icon) |
| `tone` | `"neutral" \| "good" \| "steel" \| "brass"` | `"neutral"` | Maps to bg + text token pair |
| `className` | string | `""` | Forwarded |

Tone → token mapping:
- `neutral` → `bg-ink-05 / text-ink-2`
- `good`    → `bg-good-tint / text-good`
- `steel`   → `bg-steel-tint / text-steel-deep`
- `brass`   → `bg-brass-tint / text-brass`

States: static. No hover/pressed treatment in the prototype.

### `TabBar`

Bottom navigation bar. Translucent parchment background with a heavy
backdrop blur, hairline top border. Four fixed items, in this order:
Home, Knives, History, Settings.

| Prop | Type | Default | Notes |
|---|---|---|---|
| `active` | `"home" \| "knives" \| "history" \| "settings"` | `"home"` | Visual highlight only |

Behavior:
- Active tab: text/icon switch to `text-steel-deep`, label gains
  `font-semibold`, icon stroke bumps to `1.9`.
- Inactive tabs: `text-ink-soft`, label `font-medium`.
- Items are `<a href="...">` linking to the corresponding screen file.
  In native, replace with whatever your nav controller exposes; the
  hrefs in the prototype are layout-only.
- Background is `bg-app-glass` (rgba parchment) plus
  `backdrop-blur-tab` — see `translation-notes.md` for the native
  equivalent.

States: default (per-tab active/inactive). No pressed / disabled state
designed; pressed-state highlight is a port-time decision.

Used by: 03-home, 04-knives, 11-history, 12-settings (the four root
tabs). All other screens are pushed on top of a tab and hide the bar.

## Inline-only (defined per screen, not in `ui.jsx`)

These are local helpers inside a single screen's `<script>`. If two
screens want them, lift to `ui.jsx` during the port.

### `FormRow` (in `06-add-knife.html`)

A single row in a stacked form card: uppercase kicker label on the
left, value content on the right, optional hairline top border, and an
optional blinking caret bar to indicate "this field is focused". No
real text input — the prototype shows a static value. In native this
becomes a tappable row that opens the appropriate input UI for the
field type.

Props: `label` (string), `children` (right-side value), `hairline`
(bool, draws top border), `caret` (bool, shows the focus bar).

### `Stepper` (in `06-add-knife.html`)

A 44×44 circular −/+ button used to nudge the target angle by 0.5°.
Used twice on that screen flanking the angle numeral. Props: `children`
(the glyph, e.g. `−` or `+`), `onClick`.

A near-twin (different sizes / tokens) is built inline on
`07-pre-session.html`. Worth unifying.

### `Switch` (in `12-settings.html`)

iOS-style toggle. Steel-deep when on, ink-alpha when off. The thumb
slides between `left: 2` and `left: 19` via inline style. Props:
`on` (bool). No interactive state in the prototype — taps don't toggle.

### `SettingsGroup` (in `12-settings.html`)

Titled list card. Renders a kicker title and a `bg-surface` rounded
card containing rows. Each row is one of:
- `kind: "toggle"` — label (+ optional `hint`) and a `Switch`
- `kind: "select"` — label (+ optional `hint`), value text, chevron-right
- `kind: "nav"` — label, optional trailing text, chevron-right

Props: `title` (string), `rows` (array of row descriptors).

### `IOSDevice` (in `ios-frame.jsx`)

Device bezel wrapper. Standard frame for every screen. See
`translation-notes.md` — this is purely a presentation chrome for the
web prototype and has no native equivalent (the OS provides the bezel).

## Tokens vs components

A handful of UI motifs appear repeatedly but are pure
class-compositions, not components — they are documented here so you
can recognize them when reading `screens.md`:

- **Card**: `bg-surface border border-hairline rounded-2xl-2`
  (sometimes `rounded-4xl` for hero cards, `rounded-xl-2` for compact).
- **List card with rows**: card + `overflow-hidden`, with each row
  separated by `border-t border-hairline` from index 1 onward.
- **Hero start card**: `bg-steel-card shadow-steel-card text-parchment`
  with the faint angle-mark SVG decoration. Used on Home and (visually
  echoed) on Pairing.
- **Filter chip row**: pill chips, active = `bg-ink text-parchment`,
  inactive = `border border-hairline-2 text-ink-2`.
- **Stat strip**: 3-column grid inside a card, each cell `text-center`,
  cells separated by `border-l border-hairline`. Used on
  05-knife-detail, 09-sharpen, 10-summary.

If your target framework has a component model (SwiftUI views, RN
components, Flutter widgets), promote each of these to a real
component during the port.

## States NOT designed

For honesty: across all components, these states are not represented
in the prototype and will need design or sensible defaults during port:

- **Pressed / hover** on any tappable surface (cards, list rows, tab
  bar items, CTAs). Use platform conventions.
- **Disabled** on buttons. The CTA at the bottom of every screen has
  no disabled state shown — decide per-screen what should disable it.
- **Loading** on any async surface. No spinners, skeletons, or
  shimmer designed. See per-screen notes in `screens.md`.
- **Error** banners or inline error states. Not designed.
