# Sharpening Sherpa — Design Handoff

This folder is the source of truth for the Sharpening Sherpa app's visual
and interaction design. It targets a native mobile rebuild (iOS / Android,
specific platform TBD) and is intended to be read by a separate Claude Code
session that will translate it into real native code.

The prototype is a static React + Tailwind sandbox running off a CDN —
**no build step**, no bundler, no real data layer. Treat it as a high-
fidelity wireframe with live behavior, not as a starting codebase.

## Read in this order

1. **`README.md`** — you are here. Orientation.
2. **`tokens.md`** — semantic intent of every design token.
   Companion to `tokens.css` + `tailwind.config.js`.
3. **`components.md`** — component inventory derived from `ui.jsx`.
   Contracts, variants, states, where each is used.
4. **`screens.md`** — one section per screen, in flow order. Purpose,
   layout, components used, copy, states, interactions, data needs.
5. **`flow.md`** — the intended navigation graph, grouped by user
   journey. Authoritative for "what comes after what".
6. **`translation-notes.md`** — what to watch out for when porting:
   web-only patterns, animations, platform assumptions, gaps.

## Folder structure

```
design/
├── README.md                  ← orientation (this file)
├── tokens.md                  ← semantic guide to tokens.css
├── components.md              ← inventory of ui.jsx primitives
├── screens.md                 ← per-screen spec
├── flow.md                    ← navigation graph by journey
├── translation-notes.md       ← porting guidance for Claude Code
│
├── tokens.css                 ← raw design-token values (CSS variables)
├── tailwind.config.js         ← maps tokens onto named Tailwind utilities
├── ui.jsx                     ← shared UI primitives (icons, KnifePhoto,
│                                StatusPill, TabBar) exported on window
├── ios-frame.jsx              ← iOS device bezel wrapper used in screens
│
├── index.html                 ← linked index of all screens (developer view)
├── design-system.html         ← visual reference: tokens + components
│
└── screens/
    ├── 01-onboarding.html     ← intro / value props
    ├── 02-pairing.html        ← BLE pairing
    ├── 03-home.html           ← dashboard (Home tab)
    ├── 04-knives.html         ← collection grid (Knives tab)
    ├── 05-knife-detail.html   ← single knife profile
    ├── 06-add-knife.html      ← create / edit knife
    ├── 07-pre-session.html    ← angle + grit setup
    ├── 08-calibration.html    ← level the blade on the stone
    ├── 09-sharpen.html        ← live sharpening view (the centerpiece)
    ├── 10-summary.html        ← post-session recap
    ├── 11-history.html        ← all sessions, heatmap (History tab)
    └── 12-settings.html       ← preferences (Settings tab)
```

## Running the prototype

Open `design/index.html` in any modern desktop browser. The page loads
fonts, Tailwind, and React from CDNs and links to every screen. Each
screen renders inside an iOS device frame at 402×874 (iPhone 15 Pro
logical resolution); the page background is parchment.

No server, no install. If a screen looks blank, check the browser
console — most likely a CDN failed to load.

`design-system.html` is a separate static page that lays out the type
ramp, color tokens, components, and patterns in one view. Use it as
visual reference while reading `tokens.md` and `components.md`.

## What this handoff is NOT

- **Not a codebase.** Don't port `ui.jsx` line-for-line. Use it to
  understand component contracts; rebuild in your target framework.
- **Not pixel-perfect.** Specific paddings, shadows, and font sizes are
  the result of one designer's eye on iPhone-sized canvases. Treat
  tokens as authoritative; treat per-screen pixel values as guidance.
- **Not a full state machine.** Most screens show only the happy path.
  `screens.md` calls out what loading, empty, and error states need
  even where the mockup didn't draw them.
- **Not data-modeled.** `screens.md` lists the *shape* of data each
  screen needs (e.g. "knife: name, photo, target_angle, last_sharpened
  timestamp") — not a schema. Pick your own persistence story.

## The product, in one paragraph

Sharpening Sherpa pairs with a small Bluetooth clip ("Sherpa S1") that
attaches to the spine of a knife. The clip reports bevel angle in real
time over BLE. The app keeps a profile per knife (target angle, history)
and walks the user through a sharpening session — calibration, then a
live view that shows whether they're holding the target angle, then a
summary. The aesthetic is *patient craft*: warm parchment surfaces,
steel-blue data, brass reserved for milestones.
