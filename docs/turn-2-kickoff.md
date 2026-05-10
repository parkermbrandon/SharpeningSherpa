# Turn 2: Static screens batch 1

Read in this order before doing anything:
1. `CLAUDE.md` (refresher on stack, conventions)
2. `docs/known-issues.md` (deferred work that affects current decisions)
3. `docs/turn-reports/turn-1.md` (what was built and how)
4. `design/screens.md` (per-screen specs and data requirements — primary source)
5. `design/flow.md` (navigation, especially CTAs from in-scope screens)
6. `design/components.md` and `design/ui.jsx` (reference for component extraction)

If anything is missing, stop and tell me.

## Goal

Implement five static screens against the existing in-memory repositories:
Home, Knives list, Knife detail, Add/Edit knife, Settings. Extract shared
widgets to `lib/design_system/components/` only when a pattern is used in
2+ places — let the component library emerge from real screens, don't
pre-build it.

## Definition of done

1. **Home screen** (`lib/features/home/home_screen.dart`) — Replace the
   PlaceholderScreen body with a real implementation per
   `design/screens.md` § Home. The existing `ConnectionStatusCard`
   becomes the device-status section if that matches the design;
   otherwise refactor into whatever the design specifies. Wire up:
   recent sessions strip from `SessionRepository.watchAll()`,
   suggested-knife logic from `KnifeRepository.watchAll()` + a
   last-sharpened heuristic. Implement the "Start sharpening" CTA
   navigation per `design/flow.md` — destination is currently a
   placeholder, which is fine.

2. **Knives list** (`lib/features/knives/knives_screen.dart`) — Real
   implementation reading `KnifeRepository.watchAll()`. Render per
   `design/screens.md` § Knives. Implement empty state. Tap navigates
   to `/knives/:id`. "Add knife" CTA navigates to the existing add
   route.

3. **Knife detail** (`lib/features/knives/knife_detail_screen.dart`) —
   Fetch by route param. Render per `design/screens.md` § Knife detail,
   including the sharpening-history sparkline (read from
   `SessionRepository.watchByKnife(id)`). Edit button navigates to the
   existing add/edit route with the editing param.

4. **Add/Edit knife** (`lib/features/knives/add_knife_screen.dart`) —
   Form with all `Knife` model fields: name, brand, photo (use a
   placeholder picker — real camera integration is deferred), bevel
   type selector, primary angle, secondary angle (only when bevel type
   is double), notes. On save: write via `KnifeRepository.save(...)`
   and pop. If `editingKnifeId` is provided, prefill from `getById(...)`
   and update on save. Per `design/screens.md` § Add knife.

5. **Settings** (`lib/features/settings/settings_screen.dart`) — Render
   the settings UI per `design/screens.md` § Settings. For settings
   that need state (haptic intensity, LED brightness, audio toggle,
   units, theme), back with a single Riverpod-managed local state
   holder — do NOT introduce a new repository or persistence. Settings
   are session-scoped until drift lands. Tappable rows for "firmware
   update," "data export," and "about/help" can lead to whatever
   `flow.md` specifies; if not specified, show a "coming soon" snackbar.

6. **Component extraction** — As you build the screens, extract patterns
   used 2+ times into `lib/design_system/components/` with the `Ss`
   prefix per `design/translation-notes.md`. Likely candidates: `SsCard`,
   `SsListCard`, `SsKnifePhoto`, `SsStatusPill`, `SsFilterChip`. Don't
   pre-build the inventory.

7. **Seed data for development.** Create `lib/features/knives/knives_fixtures.dart`
   that seeds 4–5 realistic knife profiles into `InMemoryKnifeRepository`
   and 8–10 realistic past sessions into `InMemorySessionRepository` on
   first run. Realistic brands, real-looking angles, and session dates
   spread over the last 60 days. Unconditional for now — pre-persistence,
   it costs nothing.

8. **States to handle** per each screen's spec:
   - Loading (briefly during initial stream subscribe)
   - Empty (knives list, recent sessions strip)
   - Error (use a token-styled error pill or banner; no complex retry flow)

9. **`flutter analyze` clean** and **`flutter run` launches without
   exceptions** on Android emulator. All five screens render correctly
   with seed data; navigation between them works.

## Non-goals

- Do NOT implement session flow screens (Pre-session, Calibration,
  Sharpen, Summary) — placeholders stay
- Do NOT implement history screens
- Do NOT implement onboarding screens
- Do NOT add drift or replace in-memory repositories
- Do NOT replace Material placeholder icons with custom iconography
- Do NOT implement dark theme
- Do NOT add tests
- Do NOT integrate real BLE — `RealBleService` stays stubbed
- Do NOT add new top-level dependencies without asking
- Do NOT polish animations or transitions beyond Flutter defaults

## Stop & report

When done, stop and write the report directly to
`docs/turn-reports/turn-2.md` as part of this turn (not chat-only).
Cover:

- File tree of what was created/modified
- Components extracted and their usage count
  (e.g., "SsCard — used in Home, Knives list, Knife detail, Settings")
- Any decisions made that weren't specified, with rationale
- Any deviations from this prompt, with rationale
- Recommended scope for turn 3
- Any concerns about screen-level decisions that might bite later

Then stop. Do not begin session-flow or history screens.