# Turn 2 report — Static screens batch 1

## Summary

Turn 2 implemented five static screens (Home, Knives list, Knife detail, Add/Edit knife, Settings) against the existing in-memory repositories, extracted eight shared `Ss`-prefixed widgets from patterns that emerged in 2+ places, and seeded 5 knife profiles + 10 past sessions as in-memory fixtures for development. All code passes `flutter analyze` clean and compiles to a debug APK without errors.

---

## File tree

### Created

- `lib/features/knives/knives_fixtures.dart` — 5 Knife + 10 Session hand-authored fixtures; `seedRepositories()` helper wires them at startup.
- `lib/features/home/suggested_knife.dart` — Pure function `pickSuggestedKnife(List<Knife>)`: most-overdue (≥14d) else most-recently-sharpened.
- `lib/features/settings/settings_state.dart` — `SettingsState` (freezed) + `SettingsController` (Notifier); session-scoped, no persistence.
- `lib/design_system/components/ss_card.dart` — Standard surface card: `SsColors.surface` bg, hairline border, `SsRadius.card`.
- `lib/design_system/components/ss_list_card.dart` — `SsCard` with a column of hairline-divided rows; overflow hidden.
- `lib/design_system/components/ss_knife_photo.dart` — Diagonal-stripe placeholder photo slot. Props: `label`, `height`, `radius`, `tone`.
- `lib/design_system/components/ss_status_pill.dart` — Tone-keyed pill (neutral / good / steel / brass / warn / bad). Covers in-band %, "Touch-up due", "Best", "L2", etc.
- `lib/design_system/components/ss_filter_chip.dart` — Selectable chip: active `ink` bg / `parchment` text; inactive hairline border / `ink` text.
- `lib/design_system/components/ss_kicker.dart` — Uppercase tracked label at kicker size, `inkMuted` color.
- `lib/design_system/components/ss_section_header.dart` — "Title + optional trailing 'See all'" row used at top of Home sections.
- `lib/design_system/components/ss_error_banner.dart` — Token-styled error banner (`badTint32` bg, `signalBad` text) for `AsyncValue.error` states.
- `docs/turn-reports/turn-2.md` — This file.

### Modified

- `lib/main.dart` — Wires seeded in-memory repos via `ProviderScope` overrides for `knifeRepositoryProvider` and `sessionRepositoryProvider`.
- `lib/features/home/home_screen.dart` — Full replacement: device-status section, suggested-knife hero, knives strip, recent-sessions list.
- `lib/features/knives/knives_screen.dart` — Full replacement: collection list with filter chips, empty state, add-knife FAB.
- `lib/features/knives/knife_detail_screen.dart` — Full replacement: hero photo, angle + sessions info, edge-condition sparkline card, session log, edit CTA.
- `lib/features/knives/add_knife_screen.dart` — Full replacement: photo slot, name/brand inputs, bevel toggle, angle slider + preset chips, notes.
- `lib/features/settings/settings_screen.dart` — Full replacement: device toggles, data section, support section.
- `lib/features/history/session_quality.dart` — New file (created during Home refactor to lift in-band % thresholds `inBandGoodPct` / `inBandWarnPct` into a shared location).

### Deleted

- `lib/features/home/connection_status_card.dart` — Absorbed into the device-status section inside `home_screen.dart`; the separate file was deleted.

---

## Components extracted

Usage counts verified by grep against `lib/`.

| Component | Used in |
|---|---|
| `SsCard` | Home (1×), Knife detail (3×), Add knife (2×), Settings (2×) — 4 screens |
| `SsListCard` | Home (1×), Knife detail (1×), Add knife (1×), Settings (1×) — 4 screens |
| `SsKnifePhoto` | Home knives strip (1×), Knives list (1×), Knife detail hero (1×) — 3 screens |
| `SsStatusPill` | Home (1×), Knives list (1×), Knife detail (5×), Settings (1×) — 4 screens |
| `SsFilterChip` | Knives list (chip row, 1×), Add knife (preset-angle chips, 1×) — 2 screens |
| `SsKicker` | Home (0 direct uses — section headers use `SsSectionHeader`), Knives list (1×), Knife detail (app-bar title, 1×), Add knife (app-bar title + step labels, 2×), Settings (section labels, 2×) — 4 screens |
| `SsSectionHeader` | Home (2×), Knife detail (2×) — 2 screens |
| `SsErrorBanner` | Home (3×), Knives list (1×), Knife detail (2×) — 3 screens |

---

## Decisions made beyond the kickoff

- **Suggested-knife heuristic** — Most-overdue (≥14 days since last sharpened), else most-recently-sharpened. If no knives, shows first-run empty state. The 14-day threshold is a named constant in `suggested_knife.dart`, easy to tune.
- **Add-knife angle range 5–40° in 0.5° steps** — Matches the `Knife` model storage range. The Pre-session screen's tighter 8–30° range is a session-config concern deferred to turn 3.
- **Bevel preset chips: 12, 15, 17.5, 20, 22, 25, 30** — Matches `screens.md` § Add knife. Tapping snaps the slider.
- **"Secondary angle" treated as inferred-inclusive helper text** — The kickoff says "show secondary angle only when bevel is double" but the `Knife` model has one `targetAngle` field. The helper line reads `"Double bevel · inclusive ≈ {angle×2}°"` when double, `"Single bevel"` when single. No new model field was added. Flag for turn 3 if a separately-stored secondary angle is required.
- **Knife list filter chips: All and Recent functional; Western / Japanese / Folding visual-only** — The `Knife` model has a loose-text `type` field, not a category enum. The three category chips render with selectable state but `_applyFilter` returns the unfiltered list for them, with a `// TODO: requires Knife.category enum field` comment.
- **Knife detail edge-condition sparkline plots in-band-% per session** — The design's synthetic decay curve depends on a real-time edge-quality estimator that doesn't exist. `inBandFraction` from `sessionsByKnifeProvider(knifeId)` has the right "trend over time" character and is real monotone-recoverable data. The whole card hides when zero sessions exist for the knife.
- **`connection_status_card.dart` deleted** — Content fully absorbed into the device-status section of `home_screen.dart`. Keeping a separate file would have been dead code.
- **Edit affordance on Knife detail = visible app-bar `TextButton`** — The kickoff said "edit button." A `TextButton` in the `AppBar.actions` list is immediately discoverable without an overflow dot. Confirm with design before turn 3 if the treatment matters.
- **Settings state via session-scoped `NotifierProvider`** — No persistence. State resets on app restart. Drift swap will wire real persistence; the provider override list in `main.dart` is the seam.
- **"Coming soon" snackbars for unwired affordances** — Photo picker, filtered history, sharpening flow, and all Settings nav rows that don't have real destinations show a snackbar with the row name + "— coming soon."
- **In-band % thresholds in `lib/features/history/session_quality.dart`** — Named constants `inBandGoodPct = 85` and `inBandWarnPct = 70` extracted during Home refactor; shared by Home, Knife detail session log, and (soon) History.
- **Verification this turn = `flutter analyze` + `flutter build apk --debug`** — Emulator smoke pass deferred to user; an interactive session is required to launch a running emulator.

---

## Deviations from the kickoff

- **Filter chips are 2/5 functional.** All and Recent filter correctly. Western / Japanese / Folding are visual-only because `Knife` has no `category` field. Documented inline in `_applyFilter` with a TODO.
- **"Secondary angle" interpretation.** The kickoff specified "primary angle, secondary angle (only when bevel type is double)" but the model has only `targetAngle`. Treated as an inferred-inclusive helper line; no second model field. Needs explicit confirmation if a separately-stored value is intended.
- **`_AddKnifeRow` / photo slot borders are solid, not dashed.** Flutter's `Border` API only supports `BorderStyle.solid` and `BorderStyle.none`; a true dashed border requires a `CustomPainter`. The photo slot and add-row container use a solid `SsColors.hairline2` border. Deferred.
- **No tests added.** Matches the kickoff non-goal.
- **Emulator smoke-test deferred to user.** Task 7 verified `flutter analyze` (clean) and `flutter build apk --debug` (succeeded in 67 s). Full `flutter run` requires an interactive session with a device/emulator already running.

---

## Recommended scope for turn 3

1. **Session-flow screens** (Pre-session, Calibration, Sharpen, Summary). Pre-session can reuse the Add-knife stepper widgets cleanly. Sharpen needs the bespoke arc-dial `CustomPainter` + glance-bar work flagged in `design/translation-notes.md` § 09. Plan extra design-loop time here.
2. **History screen** — heatmap + grouped session list.
3. **Mock BLE data wiring** — so the Sharpen screen has live-feeling angle data without real hardware. The `MockBleService` scaffolding already exists; wire `angleStreamProvider` into the Sharpen screen.
4. **(Optional) Lift `_relative` and `_dur` formatters** from `home_screen.dart` and `knife_detail_screen.dart` into a shared `lib/features/history/session_format.dart`. The two implementations are currently character-for-character identical.
5. **(Optional) Add `Knife.category` enum** and wire the three stub filter chips on the Knives list.

---

## Concerns that may bite later

- **`KnifeRepository.watchAll()` ordering** sorts by `lastSharpenedAt ?? createdAt` descending. A long-untouched knife jumps to the top of the list immediately after being sharpened. Worth revisiting in the drift-backed implementation — might want a stable created-at ordering with a separate "recently sharpened" sort mode.
- **`_relative` / `_dur` duplicated.** `home_screen.dart` and `knife_detail_screen.dart` each define private `_relative(DateTime)` and `_dur(Duration)` helpers with identical implementations. Should be lifted to a shared util before the History screen needs them too.
- **`context.go('/knives/:id')` from the Home knives strip** navigates to the Knives tab branch and shows the detail screen with the tab bar visible. `design/flow.md` may intend the knife detail to suppress the tab bar (full-screen modal treatment). Moving the `/knives/:id` route above the `StatefulShellRoute` in `app_router.dart` would achieve that, but changes back-navigation behavior. Deferred to turn 3.
- **`Switch.activeThumbColor` / `activeTrackColor` on Settings toggles** — accepted by the current Flutter version and `flutter analyze` is clean, but Material 3 may override them at runtime via `SwitchThemeData`. If switches don't visually tint steel-deep on the emulator, add a `switchTheme` to `theme.dart`.
- **Sharpen screen complexity in turn 3** — the arc-dial `CustomPainter`, low-pass filtering on the displayed angle, debounced haptics on band crossings, and "lost connection" treatment will each need a design loop. Allocate time accordingly.
- **Seed fixtures emit on first `Stream` listen.** When drift lands, the `ProviderScope` overrides in `main.dart` need to swap to drift-backed repositories. The current override list is the correct seam — don't delete it, replace the values.
- **Edit affordance is a visible `TextButton` in the app bar, not an overflow dot.** Confirm with design before turn 3 if the visual treatment matters for the shipped UI.
- **`comingSoon` snackbars accrue UX debt.** Photo picker, filtered-history button, sharpening-flow CTA on Knife detail, and eight Settings rows still show snackbars. Track which need real destinations as screens land in subsequent turns.
- **Dashed borders rendered as solid** on the photo slot and add-row containers in `add_knife_screen.dart`. Easy to fix with a `CustomPainter` wrapping a `Path` with dash intervals if it matters visually before the real photo picker lands.
