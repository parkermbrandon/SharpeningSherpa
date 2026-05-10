# Turn 2 — Static screens batch 1: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement five static Flutter screens (Home, Knives list, Knife detail, Add/Edit knife, Settings) against the existing in-memory repositories, extracting shared components into `lib/design_system/components/` only when used in 2+ places, and seed realistic fixture data on first run.

**Architecture:** Each screen is a `ConsumerWidget` (or `ConsumerStatefulWidget` where local form state is needed) that watches existing Riverpod providers (`knivesProvider`, `sessionsProvider`, `sessionsByKnifeProvider`, BLE providers) and renders against tokens in `lib/design_system/tokens.dart`. Shared visuals are extracted into `Ss`-prefixed widgets after a second use emerges. Settings state is held in a single session-scoped `StateNotifierProvider` — no new persistence layer.

**Tech Stack:** Flutter (Dart) · `flutter_riverpod` 2.x · `go_router` 17.x · `freezed` 3.x · existing `SsColors`/`SsFontSize`/`SsSpacing`/`SsRadius`/`SsShadow`/`SsTracking` tokens.

---

## File structure

### Created

| Path | Responsibility |
|---|---|
| `lib/features/knives/knives_fixtures.dart` | Pure-data fixtures: 4–5 `Knife` and 8–10 `Session` records, plus a `seedRepositories(...)` helper that writes them once. |
| `lib/features/home/suggested_knife.dart` | Pure helper: `Knife? pickSuggestedKnife(List<Knife>)`. Picks the most-overdue knife (≥14 days since last sharpened), else the most-recently-sharpened. |
| `lib/features/settings/settings_state.dart` | `SettingsState` (freezed) + `SettingsController` (`Notifier<SettingsState>`). Session-scoped; no persistence. |
| `lib/design_system/components/ss_card.dart` | Standard surface card: `SsColors.surface` bg + hairline border + `SsRadius.card`. Extracted after Task 3 confirms 2+ uses. |
| `lib/design_system/components/ss_list_card.dart` | List card: `SsCard` + a column of rows with hairline dividers between them, `overflow: hidden`. Used by Recent-sessions on Home, Session log on Knife detail, list cards on Settings. |
| `lib/design_system/components/ss_knife_photo.dart` | Diagonal-stripe placeholder matching `KnifePhoto` from `ui.jsx`. Props: `label`, `height`, `radius`, `tone`. |
| `lib/design_system/components/ss_status_pill.dart` | Tone-keyed pill (`neutral`/`good`/`steel`/`brass`/`warn`/`bad`). Used wherever the design has the in-band %, "Touch-up", "Best", "L2", etc. |
| `lib/design_system/components/ss_filter_chip.dart` | Selectable pill chip: active `bg-ink/text-parchment`, inactive `border-hairline-2/text-ink2`. Used on Knives list and (likely) Settings choosers later. |
| `lib/design_system/components/ss_kicker.dart` | Uppercase tracked label — `kicker` size, `inkMuted`, `tracking-kicker`. Replaces the inline kicker pattern that appears on every screen. |
| `lib/design_system/components/ss_section_header.dart` | "Title + optional trailing 'See all'" row used at the top of Home sections. |
| `lib/design_system/components/ss_error_banner.dart` | Token-styled error pill (`bad-tint32` bg, `signalBad` text). Shown when `AsyncValue.error`. |
| `docs/turn-reports/turn-2.md` | Final stop-report (created in Task 9). |

### Modified

| Path | Change |
|---|---|
| `lib/main.dart` | Wire fixtures: replace bare `ProviderScope` with one that overrides `knifeRepositoryProvider` and `sessionRepositoryProvider` with seeded in-memory repos. |
| `lib/features/home/home_screen.dart` | Full replacement — drop `PlaceholderScreen` + `ConnectionStatusCard` and render the real Home. |
| `lib/features/home/connection_status_card.dart` | Either delete (if its content is fully absorbed into the new Home device-status section) or refactor to a slimmer `_HomeDeviceStatusRow` widget kept inside `home_screen.dart`. Plan assumes deletion (decision rationale in Task 2). |
| `lib/features/knives/knives_screen.dart` | Full replacement. |
| `lib/features/knives/knife_detail_screen.dart` | Full replacement. |
| `lib/features/knives/add_knife_screen.dart` | Full replacement. |
| `lib/features/settings/settings_screen.dart` | Full replacement. |

### Untouched (per non-goals)

`onboarding_screen.dart`, `pairing_screen.dart`, `pre_session_screen.dart`, `calibration_screen.dart`, `sharpen_screen.dart`, `summary_screen.dart`, `history_screen.dart`, `app_router.dart`, `app_shell.dart`, `theme.dart`, `tokens.dart`.

### Routing

The router (`lib/routing/app_router.dart`) already has every route this turn needs:
- `/home`, `/knives`, `/knives/:id`, `/settings` — tab branches
- `/add-knife?editId=...` — modal route, top-level

No changes to `app_router.dart` in this turn.

---

## Cross-cutting decisions (resolved before code)

These decisions show up across multiple screens. They're locked here so the per-task code is consistent.

| Decision | Choice | Rationale |
|---|---|---|
| **Suggested-knife heuristic** (Home hero) | If any knife has `lastSharpenedAt` ≥14 days ago, pick the *most overdue*. Else pick the *most-recently-sharpened*. If no knives at all, show first-run empty state. | Matches the design's "Touch-up recommended" language (`screens.md` § Home). 14d picked as a sensible default; tunable later. |
| **Add-knife angle range** | 5–40°, step 0.5°. | Matches the `Knife` model storage range. The Pre-session screen's tighter 8–30° range is a session-config concern and isn't built this turn. |
| **Bevel preset chips** | 12, 15, 17.5, 20, 22, 25, 30. Tap snaps target angle to the value. | Per `screens.md` § Add knife. |
| **Bevel-type segmented control** | Two-segment toggle: Single / Double. Defaults to `BevelType.double`. Helper line under it: `"Double bevel · inclusive ≈ {angle*2}°"` when double, `"Single bevel"` when single. | Matches `screens.md` § 06. |
| **"Secondary angle" on double bevels** | The kickoff says "primary angle, secondary angle (only when bevel type is double)" but the `Knife` model has a single `targetAngle` field — no `secondaryAngle`. Plan reads the kickoff as "show the inferred inclusive angle when bevel is double," which is what the helper line above already does. **No new model field is added.** Flag this in the turn-2 report as a kickoff/model interpretation; if the user wanted a separately-stored secondary angle, that needs a model change in turn 3. | Avoids changing `knives_models.dart` (and re-running freezed codegen) for an interpretation question. |
| **Photo picker on Add knife** | Tappable dashed photo-slot card. On tap → `ScaffoldMessenger.showSnackBar('Photo picker — coming soon')`. `Knife.photoPath` stays null. | Kickoff defers real camera integration. |
| **Knife list filter chips** | Render the chip row (All / Recent / Western / Japanese / Folding) with selectable visual state, but only "All" and "Recent" actually filter. The category chips are visual-only with a `// TODO: requires Knife.category field` comment. | Knife model has only loose-text `type`; categorical filter requires a model change out of scope here. Documented as a deviation in Task 9. |
| **Knife detail "edge condition" sparkline** | Render the per-knife `inBandFraction` series from `sessionsByKnifeProvider(knifeId)` — one point per session, brass dots at each session marker. Hide the whole card if zero sessions for this knife. | The design's synthetic decay-curve depends on a real-time edge-quality estimator that doesn't exist. In-band-% is real, monotone-recoverable data with the right "trend over time" character. Documented in Task 4. |
| **Recent-sessions empty state on Home** | Show a parchment empty card: `"No sessions yet · Sharpen a knife to start your log."` instead of hiding the section. | Surfaces a "what to do next" affordance even when data is sparse. |
| **Settings rows that don't have screens yet** | Tap → `ScaffoldMessenger.showSnackBar('{Row name} — coming soon')`. Applies to: firmware update, data export, about/help, plus every "select" picker (units, theme, etc.) and every "nav" sub-screen. The "Recalibrate device" row is wired to `context.push(AppRoutes.recalibrate)` since that route already exists. | Kickoff. |
| **Empty/error state styling** | Empty: a plain `SsCard` with body copy `inkMuted`, no icon. Error: `SsErrorBanner` (token-styled pill); no retry button. Loading: `SizedBox.shrink()` — streams emit synchronously from the in-memory repos so loading is invisible in practice. | Kickoff #8. |
| **Component prefix** | `Ss` (e.g., `SsCard`, `SsKnifePhoto`). | `design/translation-notes.md` and the existing `SsColors` token classes. |
| **Imports** | Use relative imports inside `lib/features/...` — matches existing `home_screen.dart` and `app_router.dart` style. | Convention. |

---

## Task 1: Seed fixtures + repository wiring

**Files:**
- Create: `lib/features/knives/knives_fixtures.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1.1: Create the fixtures module.**

Write `lib/features/knives/knives_fixtures.dart`. This module exposes pure data plus a helper to seed the in-memory repos at app start.

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../history/history_models.dart';
import '../history/session_repository.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

/// Anchor "now" used to compute realistic relative dates. We freeze it to
/// the moment seeding runs so a single fixtures invocation produces a
/// self-consistent set of timestamps.
DateTime _now() => DateTime.now().toUtc();

/// Hand-authored knife profiles. Realistic brands, varied bevel geometry,
/// and one knife with no sessions yet (acts as a "new" affordance source).
List<Knife> buildKnifeFixtures() {
  final now = _now();
  return [
    Knife(
      id: 'k-tojiro-petty',
      name: 'Tojiro Petty',
      subLabel: 'Petty 6" · VG-10',
      type: 'petty',
      lengthInches: 6.0,
      steel: 'VG-10',
      targetAngle: 15.0,
      bevelType: BevelType.double,
      notes: 'Honyaki — watch the kissaki near the tip.',
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 4)),
      lifetimeStrokes: 1240,
      createdAt: now.subtract(const Duration(days: 220)),
    ),
    Knife(
      id: 'k-shun-classic',
      name: 'Shun Classic Chef',
      subLabel: 'Chef 8" · VG-MAX',
      type: 'chef',
      lengthInches: 8.0,
      steel: 'VG-MAX',
      targetAngle: 16.0,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 18)),
      lifetimeStrokes: 3420,
      createdAt: now.subtract(const Duration(days: 410)),
    ),
    Knife(
      id: 'k-wusthof-classic',
      name: 'Wüsthof Classic',
      subLabel: 'Chef 8" · X50CrMoV15',
      type: 'chef',
      lengthInches: 8.0,
      steel: 'X50CrMoV15',
      targetAngle: 20.0,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 32)),
      lifetimeStrokes: 5810,
      createdAt: now.subtract(const Duration(days: 700)),
    ),
    Knife(
      id: 'k-takeda-nakiri',
      name: 'Takeda Nakiri',
      subLabel: 'Nakiri 6.5" · Aogami Super',
      type: 'nakiri',
      lengthInches: 6.5,
      steel: 'Aogami Super',
      targetAngle: 12.0,
      bevelType: BevelType.single,
      notes: 'Single bevel — sharpen the right face only.',
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 8)),
      lifetimeStrokes: 980,
      createdAt: now.subtract(const Duration(days: 95)),
    ),
    Knife(
      id: 'k-spyderco-paramilitary',
      name: 'Spyderco Paramilitary 2',
      subLabel: 'Folder 3.4" · CPM-S30V',
      type: 'folder',
      lengthInches: 3.4,
      steel: 'CPM-S30V',
      targetAngle: 17.5,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.placeholder,
      lastSharpenedAt: null, // never sharpened
      lifetimeStrokes: 0,
      createdAt: now.subtract(const Duration(days: 12)),
    ),
  ];
}

/// Hand-authored session log spread across the last 60 days. Sessions
/// reference knives by id from [buildKnifeFixtures].
List<Session> buildSessionFixtures() {
  final now = _now();
  return [
    _session(
      id: 's-001',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 4,
      duration: const Duration(minutes: 11, seconds: 42),
      strokes: 124,
      inBand: 0.92,
      avgDev: 0.42,
      maxDev: 1.85,
      target: 15.0,
      isBest: true,
    ),
    _session(
      id: 's-002',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 8,
      duration: const Duration(minutes: 14, seconds: 3),
      strokes: 156,
      inBand: 0.87,
      avgDev: 0.55,
      maxDev: 2.10,
      target: 12.0,
    ),
    _session(
      id: 's-003',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 18,
      duration: const Duration(minutes: 16, seconds: 30),
      strokes: 198,
      inBand: 0.78,
      avgDev: 0.81,
      maxDev: 2.94,
      target: 16.0,
    ),
    _session(
      id: 's-004',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 22,
      duration: const Duration(minutes: 9, seconds: 15),
      strokes: 102,
      inBand: 0.81,
      avgDev: 0.69,
      maxDev: 2.40,
      target: 15.0,
    ),
    _session(
      id: 's-005',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 32,
      duration: const Duration(minutes: 19, seconds: 48),
      strokes: 240,
      inBand: 0.72,
      avgDev: 1.10,
      maxDev: 3.40,
      target: 20.0,
    ),
    _session(
      id: 's-006',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 38,
      duration: const Duration(minutes: 13, seconds: 21),
      strokes: 168,
      inBand: 0.83,
      avgDev: 0.66,
      maxDev: 2.18,
      target: 16.0,
    ),
    _session(
      id: 's-007',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 41,
      duration: const Duration(minutes: 12, seconds: 5),
      strokes: 138,
      inBand: 0.89,
      avgDev: 0.50,
      maxDev: 1.95,
      target: 12.0,
    ),
    _session(
      id: 's-008',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 47,
      duration: const Duration(minutes: 10, seconds: 30),
      strokes: 116,
      inBand: 0.85,
      avgDev: 0.58,
      maxDev: 2.05,
      target: 15.0,
    ),
    _session(
      id: 's-009',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 53,
      duration: const Duration(minutes: 18, seconds: 12),
      strokes: 222,
      inBand: 0.69,
      avgDev: 1.22,
      maxDev: 3.65,
      target: 20.0,
    ),
    _session(
      id: 's-010',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 58,
      duration: const Duration(minutes: 15, seconds: 0),
      strokes: 184,
      inBand: 0.80,
      avgDev: 0.73,
      maxDev: 2.40,
      target: 16.0,
    ),
  ];
}

Session _session({
  required String id,
  required String knifeId,
  required String knifeName,
  required int daysAgo,
  required Duration duration,
  required int strokes,
  required double inBand,
  required double avgDev,
  required double maxDev,
  required double target,
  bool isBest = false,
}) {
  return Session(
    id: id,
    knifeId: knifeId,
    knifeName: knifeName,
    startedAt: _now().subtract(Duration(days: daysAgo)),
    duration: duration,
    strokes: strokes,
    inBandFraction: inBand,
    avgDeviationDeg: avgDev,
    maxDeviationDeg: maxDev,
    isPersonalBest: isBest,
    targetAngleDeg: target,
    toleranceDeg: 1.0,
    bevelSeries: const [],
    gritBreakdown: null,
    note: null,
  );
}

/// Build seeded in-memory repositories ready to drop into ProviderScope
/// overrides. Returns a `(knifeRepo, sessionRepo)` record.
({KnifeRepository knives, SessionRepository sessions}) buildSeededRepositories() {
  return (
    knives: InMemoryKnifeRepository(seed: buildKnifeFixtures()),
    sessions: InMemorySessionRepository(seed: buildSessionFixtures()),
  );
}

/// ProviderScope override list for the seeded repos. Use from `main.dart`.
List<Override> seededRepositoryOverrides() {
  final repos = buildSeededRepositories();
  return [
    knifeRepositoryProvider.overrideWithValue(repos.knives),
    sessionRepositoryProvider.overrideWithValue(repos.sessions),
  ];
}
```

- [ ] **Step 1.2: Wire the seeded overrides into `main.dart`.**

Replace the body of `lib/main.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/knives/knives_fixtures.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: seededRepositoryOverrides(),
      child: const SharpeningSherpaApp(),
    ),
  );
}
```

- [ ] **Step 1.3: Sanity-run analyze.**

```
flutter analyze
```
Expected: clean (no new warnings introduced by fixtures).

- [ ] **Step 1.4: Commit.**

```
git add lib/features/knives/knives_fixtures.dart lib/main.dart
git commit -m "feat(turn-2): seed in-memory knife and session fixtures"
```

---

## Task 2: Home screen

**Files:**
- Create: `lib/features/home/suggested_knife.dart`
- Modify: `lib/features/home/home_screen.dart`
- Delete: `lib/features/home/connection_status_card.dart` (its content is absorbed into the new device-status row; the kickoff explicitly OKs replacing it.)

The Home layout, top → bottom (per `design/screens.md` § Home):

1. Device status row (connection dot + "Sherpa S1 · {state}" + battery%).
2. Greeting block ("Friday morning" + "Ready when you are.").
3. Hero "Continue" card — steel gradient, parchment text, big target angle, "Start" button. Uses suggested knife.
4. "Your knives" — section header + horizontal `ListView` of small knife cards, "See all" → `/knives`.
5. "Recent sessions" — section header + list card of three rows. Empty state: parchment card with "No sessions yet" copy.

- [ ] **Step 2.1: Implement the suggested-knife helper.**

Create `lib/features/home/suggested_knife.dart`:

```dart
import '../knives/knives_models.dart';

/// Picks the knife to surface in the Home "Continue" hero card.
///
/// Priority:
/// 1. Most-overdue knife with `lastSharpenedAt` ≥14 days ago.
/// 2. Most-recently-sharpened knife.
/// 3. null if the collection is empty.
///
/// Knives that have never been sharpened (`lastSharpenedAt == null`) are
/// not eligible — they're surfaced via the "Your knives" strip instead.
Knife? pickSuggestedKnife(List<Knife> knives, {DateTime? now}) {
  final reference = now ?? DateTime.now().toUtc();
  final sharpened = knives.where((k) => k.lastSharpenedAt != null).toList();
  if (sharpened.isEmpty) return null;

  const overdueThreshold = Duration(days: 14);
  final overdue = sharpened
      .where((k) => reference.difference(k.lastSharpenedAt!) >= overdueThreshold)
      .toList();
  if (overdue.isNotEmpty) {
    overdue.sort((a, b) => a.lastSharpenedAt!.compareTo(b.lastSharpenedAt!));
    return overdue.first; // oldest = most overdue
  }
  sharpened.sort((a, b) => b.lastSharpenedAt!.compareTo(a.lastSharpenedAt!));
  return sharpened.first; // most recent
}

/// Days-since-last-sharpened, capped at 999 to keep copy short. Returns
/// null for never-sharpened knives.
int? daysSinceSharpened(Knife knife, {DateTime? now}) {
  if (knife.lastSharpenedAt == null) return null;
  final diff = (now ?? DateTime.now().toUtc()).difference(knife.lastSharpenedAt!);
  return diff.inDays.clamp(0, 999);
}
```

- [ ] **Step 2.2: Replace `home_screen.dart` with the real Home.**

Full file content. Section comments mark the visual blocks. Inline `_DeviceStatusRow`, `_HeroContinueCard`, `_KnivesStrip`, `_RecentSessionsCard`, `_GreetingBlock` widgets — none are extracted into the design system yet (extraction happens in Task 3 once a second use confirms the pattern).

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../history/history_models.dart';
import '../history/session_repository.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';
import 'suggested_knife.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(SsSpacing.s5_5, 12, SsSpacing.s5_5, 24),
          children: [
            const _DeviceStatusRow(),
            const SizedBox(height: 24),
            _GreetingBlock(now: DateTime.now()),
            const SizedBox(height: 20),
            _HeroContinueCard(knivesAsync: knivesAsync),
            const SizedBox(height: 28),
            _SectionHeader(
              title: 'Your knives',
              trailing: 'See all',
              onTrailing: () => context.go(AppRoutes.knives),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 168,
              child: _KnivesStrip(knivesAsync: knivesAsync),
            ),
            const SizedBox(height: 28),
            const _SectionHeader(title: 'Recent sessions'),
            const SizedBox(height: 12),
            _RecentSessionsCard(sessionsAsync: sessionsAsync),
          ],
        ),
      ),
    );
  }
}

// — Device status row ----------------------------------------------------

class _DeviceStatusRow extends ConsumerWidget {
  const _DeviceStatusRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final battery = ref.watch(batteryLevelProvider).valueOrNull;

    final dotColor = switch (connection) {
      BleConnectionState.connected => SsColors.signalGood,
      BleConnectionState.connecting || BleConnectionState.disconnecting =>
        SsColors.signalWarn,
      BleConnectionState.disconnected => SsColors.signalBad,
    };
    final label = switch (connection) {
      BleConnectionState.connected => 'Sherpa S1 · Connected',
      BleConnectionState.connecting => 'Sherpa S1 · Connecting…',
      BleConnectionState.disconnecting => 'Sherpa S1 · Disconnecting…',
      BleConnectionState.disconnected => 'Sherpa S1 · Disconnected',
    };
    final batteryText = battery == null ? '—' : '$battery%';

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: SsFontSize.body,
              fontWeight: FontWeight.w500,
              color: SsColors.ink,
            ),
          ),
        ),
        Text(
          batteryText,
          style: TextStyle(
            fontSize: SsFontSize.body,
            color: SsColors.ink2,
            fontFamily: SsFontFamily.mono,
            fontFeatures: SsFontFamily.monoFeatures,
          ),
        ),
      ],
    );
  }
}

// — Greeting -------------------------------------------------------------

class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final weekday = _weekdayName(now.weekday);
    final partOfDay = _partOfDay(now.hour);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$weekday $partOfDay',
          style: TextStyle(
            fontSize: SsFontSize.kicker,
            fontWeight: FontWeight.w600,
            color: SsColors.inkMuted,
            letterSpacing:
                SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.kicker),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ready when you are.',
          style: TextStyle(
            fontSize: SsFontSize.h1Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
            letterSpacing:
                SsTracking.absoluteFor(SsTracking.tight2, SsFontSize.h1Lg),
          ),
        ),
      ],
    );
  }

  String _weekdayName(int w) => const [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday',
        'Friday', 'Saturday', 'Sunday',
      ][w - 1];

  String _partOfDay(int hour) {
    if (hour < 5) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

// — Hero "Continue" card -------------------------------------------------

class _HeroContinueCard extends StatelessWidget {
  const _HeroContinueCard({required this.knivesAsync});
  final AsyncValue<List<Knife>> knivesAsync;

  @override
  Widget build(BuildContext context) {
    return knivesAsync.when(
      loading: () => const SizedBox(height: 200),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load knives.'),
      data: (knives) {
        final suggested = pickSuggestedKnife(knives);
        if (suggested == null) {
          return const _FirstRunHeroCard();
        }
        return _SuggestedHeroCard(knife: suggested);
      },
    );
  }
}

class _SuggestedHeroCard extends StatelessWidget {
  const _SuggestedHeroCard({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final lastCopy = days == null
        ? 'Never sharpened'
        : days == 0
            ? 'Sharpened today'
            : '$days ${days == 1 ? "day" : "days"} since last pass';
    final headline = (days != null && days >= 14)
        ? 'Touch-up recommended.'
        : 'Pick up where you left off.';

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      decoration: BoxDecoration(
        gradient: SsGradient.steelCard,
        borderRadius: BorderRadius.circular(SsRadius.hero),
        boxShadow: SsShadow.steelCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CONTINUE · ${knife.name.toUpperCase()}',
            style: TextStyle(
              fontSize: SsFontSize.kickerSm,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment70,
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kickerWide, SsFontSize.kickerSm),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                knife.targetAngle.toStringAsFixed(
                    knife.targetAngle.truncateToDouble() == knife.targetAngle ? 0 : 1),
                style: TextStyle(
                  fontSize: SsFontSize.num2xl,
                  fontWeight: FontWeight.w600,
                  color: SsColors.parchment,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight3, SsFontSize.num2xl),
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '°',
                  style: TextStyle(
                    fontSize: SsFontSize.h2,
                    color: SsColors.parchment70,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            headline,
            style: const TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w500,
              color: SsColors.parchment85,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lastCopy,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.parchment60,
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () {
                // Session-flow start CTA — destination is a placeholder per
                // turn-2-kickoff. When session screens land in turn 3, this
                // should go to AppRoutes.preSession with the suggested knife.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sharpening flow — coming soon')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SsColors.parchment,
                foregroundColor: SsColors.ink,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SsRadius.card),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              icon: const Icon(Icons.play_arrow, size: 18),
              label: const Text('Start',
                  style: TextStyle(fontSize: SsFontSize.btn, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstRunHeroCard extends StatelessWidget {
  const _FirstRunHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: SsGradient.steelCard,
        borderRadius: BorderRadius.circular(SsRadius.hero),
        boxShadow: SsShadow.steelCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME',
            style: TextStyle(
              fontSize: SsFontSize.kickerSm,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment70,
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kickerWide, SsFontSize.kickerSm),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Add your first knife',
            style: TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Profiles unlock target angles, history, and the right grit progression.',
            style: TextStyle(fontSize: SsFontSize.bodySm, color: SsColors.parchment70),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => context.push(AppRoutes.addKnife),
            style: ElevatedButton.styleFrom(
              backgroundColor: SsColors.parchment,
              foregroundColor: SsColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SsRadius.card),
              ),
              elevation: 0,
            ),
            child: const Text('Add a knife',
                style: TextStyle(fontSize: SsFontSize.btn, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// — Section header -------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing, this.onTrailing});
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: SsFontSize.h3,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailing,
            behavior: HitTestBehavior.opaque,
            child: Text(
              trailing!,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w500,
                color: SsColors.steelDeep,
              ),
            ),
          ),
      ],
    );
  }
}

// — Knives strip ---------------------------------------------------------

class _KnivesStrip extends StatelessWidget {
  const _KnivesStrip({required this.knivesAsync});
  final AsyncValue<List<Knife>> knivesAsync;

  @override
  Widget build(BuildContext context) {
    return knivesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load knives.'),
      data: (knives) {
        if (knives.isEmpty) {
          return const _EmptyCard(message: 'No knives yet. Add one to get started.');
        }
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: knives.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final k = knives[i];
            return _KnifeShortcut(
              knife: k,
              onTap: () => context.go('${AppRoutes.knives}/${k.id}'),
            );
          },
        );
      },
    );
  }
}

class _KnifeShortcut extends StatelessWidget {
  const _KnifeShortcut({required this.knife, required this.onTap});
  final Knife knife;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final daysCopy = days == null ? 'New' : '$days d';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: SsColors.surface,
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inline knife photo placeholder. Extracted into SsKnifePhoto in Task 3.
            Container(
              height: 72,
              decoration: BoxDecoration(
                color: knife.tone == KnifeTone.placeholder
                    ? SsColors.bgCanvas
                    : SsColors.surfaceSunk,
                borderRadius: BorderRadius.circular(SsRadius.md2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              knife.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${knife.targetAngle.toStringAsFixed(knife.targetAngle.truncateToDouble() == knife.targetAngle ? 0 : 1)}°',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.steelDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  daysCopy,
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// — Recent sessions ------------------------------------------------------

class _RecentSessionsCard extends StatelessWidget {
  const _RecentSessionsCard({required this.sessionsAsync});
  final AsyncValue<List<Session>> sessionsAsync;

  @override
  Widget build(BuildContext context) {
    return sessionsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load sessions.'),
      data: (sessions) {
        if (sessions.isEmpty) {
          return const _EmptyCard(
            message: 'No sessions yet · Sharpen a knife to start your log.',
          );
        }
        final visible = sessions.take(3).toList();
        return Container(
          decoration: BoxDecoration(
            color: SsColors.surface,
            borderRadius: BorderRadius.circular(SsRadius.card),
            border: Border.all(color: SsColors.hairline),
          ),
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: SsColors.hairline),
                _SessionRow(session: visible[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final inBandPct = (session.inBandFraction * 100).round();
    final pctColor = inBandPct >= 85
        ? SsColors.signalGood
        : inBandPct >= 70
            ? SsColors.signalWarn
            : SsColors.signalBad;
    final pctTint = inBandPct >= 85
        ? SsColors.signalGoodTint
        : inBandPct >= 70
            ? SsColors.warnTint
            : SsColors.badTint32;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.knifeName,
                  style: const TextStyle(
                    fontSize: SsFontSize.body,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_relative(session.startedAt)} · ${session.strokes} strokes · ${_dur(session.duration)}',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: pctTint,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$inBandPct%',
              style: TextStyle(
                fontSize: SsFontSize.caption,
                fontWeight: FontWeight.w600,
                color: pctColor,
                fontFamily: SsFontFamily.mono,
                fontFeatures: SsFontFamily.monoFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _relative(DateTime when) {
    final diff = DateTime.now().toUtc().difference(when);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  String _dur(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}

// — Local helpers (will be extracted in Task 3 once a second use lands) -

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SsColors.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: Border.all(color: SsColors.hairline),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: SsFontSize.bodySm, color: SsColors.inkMuted),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.badTint32,
        borderRadius: BorderRadius.circular(SsRadius.md2),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.signalBad,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
```

- [ ] **Step 2.3: Delete `connection_status_card.dart`.**

```
git rm lib/features/home/connection_status_card.dart
```

Reason: every consumer of the card was the old placeholder Home; the new Home embeds the device-status row directly, so the file's last reference disappears. Keeping the providers it watched (`connectionStateProvider`, `angleStreamProvider`, `batteryLevelProvider`) untouched per the kickoff's "Keep the providers it watches stable" note in the original card's doc comment.

- [ ] **Step 2.4: Run `flutter analyze`.**

```
flutter analyze
```
Expected: clean.

- [ ] **Step 2.5: Run on Android emulator and verify Home renders.**

```
flutter run -d <emulator-id>
```

Manual checks (from a cold launch):
- Device status row shows "Sherpa S1 · {state}" + battery%; no exception.
- Greeting block reflects the current weekday + time-of-day.
- Hero card shows the suggested knife (one of: Wüsthof Classic at 32d overdue, or Shun Classic at 18d overdue — depending on which is older). Tapping "Start" shows the "coming soon" snackbar.
- "Your knives" strip shows 5 knives, scrolls horizontally, taps navigate to `/knives/:id` (placeholder until Task 4).
- "Recent sessions" shows the 3 newest sessions, each with name/date/strokes/duration and a colored % pill.

- [ ] **Step 2.6: Commit.**

```
git add lib/features/home/home_screen.dart lib/features/home/suggested_knife.dart
git rm lib/features/home/connection_status_card.dart
git commit -m "feat(home): real Home screen with device status, hero, knives strip, recent sessions"
```

---

## Task 3: Knives list — and first wave of component extraction

**Files:**
- Modify: `lib/features/knives/knives_screen.dart`
- Create: `lib/design_system/components/ss_card.dart`
- Create: `lib/design_system/components/ss_knife_photo.dart`
- Create: `lib/design_system/components/ss_status_pill.dart`
- Create: `lib/design_system/components/ss_filter_chip.dart`
- Create: `lib/design_system/components/ss_kicker.dart`
- Create: `lib/design_system/components/ss_section_header.dart`
- Create: `lib/design_system/components/ss_error_banner.dart`
- Modify: `lib/features/home/home_screen.dart` (refactor to use newly extracted components)

**Why extraction happens here:** Home (Task 2) introduced the patterns. Knives (Task 3) needs a card surface, knife photo placeholder, % pill, section header, and filter chips. With two screens needing each of these, the kickoff's "extract on 2+" rule fires.

- [ ] **Step 3.1: Create `lib/design_system/components/ss_card.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

/// Standard surface card: parchment-on-parchment with a hairline border.
/// Pass [padding] to add interior gutter; defaults to no padding so list
/// cards (which manage their own row padding) can use it as a frame.
class SsCard extends StatelessWidget {
  const SsCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = SsRadius.card,
    this.color = SsColors.surface,
    this.border = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: SsColors.hairline) : null,
      ),
      child: child,
    );
  }
}
```

- [ ] **Step 3.2: Create `lib/design_system/components/ss_knife_photo.dart`.**

Diagonal stripe pattern via `CustomPainter` to match `bg-stripes` from `ui.jsx` (135° repeating linear gradient). Token-driven; `tone: placeholder` swaps the surface to canvas.

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

enum SsKnifePhotoTone { regular, muted }

/// Diagonal-stripe placeholder standing in for a knife photograph.
/// Matches the `KnifePhoto` component in `design/ui.jsx`.
class SsKnifePhoto extends StatelessWidget {
  const SsKnifePhoto({
    super.key,
    this.label = 'PHOTO',
    this.height = 120,
    this.radius = SsRadius.lg2,
    this.tone = SsKnifePhotoTone.regular,
  });

  final String label;
  final double height;
  final double radius;
  final SsKnifePhotoTone tone;

  @override
  Widget build(BuildContext context) {
    final base = tone == SsKnifePhotoTone.muted
        ? SsColors.bgCanvas
        : SsColors.surfaceSunk;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _StripePainter(base: base),
          child: Stack(
            children: [
              Positioned(
                left: 10,
                bottom: 8,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: SsFontFamily.mono,
                    fontSize: SsFontSize.meta,
                    color: SsColors.ink42,
                    fontWeight: FontWeight.w500,
                    letterSpacing: SsTracking.absoluteFor(
                        SsTracking.kickerWide, SsFontSize.meta),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter({required this.base});
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = base;
    canvas.drawRect(Offset.zero & size, bg);

    final stripe = Paint()
      ..color = SsColors.ink05
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // 135° stripes, 14px gap.
    const period = 14.0;
    final diag = size.width + size.height;
    for (double d = -size.height; d < diag; d += period) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), stripe);
    }
  }

  @override
  bool shouldRepaint(covariant _StripePainter oldDelegate) =>
      oldDelegate.base != base;
}
```

- [ ] **Step 3.3: Create `lib/design_system/components/ss_status_pill.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

enum SsPillTone { neutral, good, warn, bad, steel, brass }

class SsStatusPill extends StatelessWidget {
  const SsStatusPill({
    super.key,
    required this.label,
    this.tone = SsPillTone.neutral,
    this.mono = false,
  });

  final String label;
  final SsPillTone tone;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      SsPillTone.neutral => (SsColors.ink05, SsColors.ink2),
      SsPillTone.good => (SsColors.signalGoodTint, SsColors.signalGood),
      SsPillTone.warn => (SsColors.warnTint, SsColors.signalWarn),
      SsPillTone.bad => (SsColors.badTint32, SsColors.signalBad),
      SsPillTone.steel => (SsColors.steelTint, SsColors.steelDeep),
      SsPillTone.brass => (SsColors.brassTint, SsColors.brass),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: SsFontSize.caption,
          fontWeight: FontWeight.w600,
          color: fg,
          fontFamily: mono ? SsFontFamily.mono : SsFontFamily.ui,
          fontFeatures: mono ? SsFontFamily.monoFeatures : null,
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.4: Create `lib/design_system/components/ss_filter_chip.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

class SsFilterChip extends StatelessWidget {
  const SsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? SsColors.ink : Colors.transparent,
          border: selected ? null : Border.all(color: SsColors.hairline2),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: SsFontSize.bodySm,
            fontWeight: FontWeight.w500,
            color: selected ? SsColors.parchment : SsColors.ink2,
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.5: Create `lib/design_system/components/ss_kicker.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

/// Uppercase, tracked label — the "kicker" pattern that appears above
/// every section title and inside hero cards. Use when a section needs
/// a quiet over-title.
class SsKicker extends StatelessWidget {
  const SsKicker(this.text, {super.key, this.color = SsColors.inkMuted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: SsFontSize.kicker,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing:
            SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.kicker),
      ),
    );
  }
}
```

- [ ] **Step 3.6: Create `lib/design_system/components/ss_section_header.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

/// Section header used on Home and (soon) Knife detail. Title + optional
/// trailing affordance (e.g., "See all").
class SsSectionHeader extends StatelessWidget {
  const SsSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailing,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: SsFontSize.h3,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailing,
            behavior: HitTestBehavior.opaque,
            child: Text(
              trailing!,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w500,
                color: SsColors.steelDeep,
              ),
            ),
          ),
      ],
    );
  }
}
```

- [ ] **Step 3.7: Create `lib/design_system/components/ss_error_banner.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';

class SsErrorBanner extends StatelessWidget {
  const SsErrorBanner({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.badTint32,
        borderRadius: BorderRadius.circular(SsRadius.md2),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.signalBad,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.8: Refactor `home_screen.dart` to use the new components.**

In `lib/features/home/home_screen.dart`:
- Delete the inline `_SectionHeader`, `_ErrorBanner`, and the inline knife-photo container in `_KnifeShortcut`.
- Import `package:flutter/material.dart`-relative paths for the new components.
- Replace `_SectionHeader(...)` calls with `SsSectionHeader(...)`.
- Replace the inline error banner with `SsErrorBanner(message: ...)`.
- Replace the `_KnifeShortcut` photo `Container` with `SsKnifePhoto(height: 72, radius: SsRadius.md2, tone: knife.tone == KnifeTone.placeholder ? SsKnifePhotoTone.muted : SsKnifePhotoTone.regular)`.
- Replace the inline session % pill in `_SessionRow` with `SsStatusPill(label: '$inBandPct%', tone: <derived>, mono: true)`.
- Wrap the recent-sessions list `Container` in an `SsCard` (passing `padding: EdgeInsets.zero`).

Imports to add at the top of `home_screen.dart`:
```dart
import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_section_header.dart';
import '../../design_system/components/ss_status_pill.dart';
```

- [ ] **Step 3.9: Replace `lib/features/knives/knives_screen.dart`.**

Layout per `design/screens.md` § 04:
1. Header with kicker (`COLLECTION · {n}`) + title (`Knives`).
2. Filter chip row (All / Recent / Western / Japanese / Folding) — selectable visual state; All & Recent filter, others are no-ops with a `// TODO: needs Knife.category` note.
3. 2-column `GridView` of knife cards.
4. Full-width dashed "Add a knife" card spanning both columns at the end.
5. Empty state when zero knives: a single big dashed-border "Add a knife" CTA card centered.

Full file:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../home/suggested_knife.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

enum _KnivesFilter { all, recent, western, japanese, folding }

class KnivesScreen extends ConsumerStatefulWidget {
  const KnivesScreen({super.key});

  @override
  ConsumerState<KnivesScreen> createState() => _KnivesScreenState();
}

class _KnivesScreenState extends ConsumerState<KnivesScreen> {
  _KnivesFilter _filter = _KnivesFilter.all;

  @override
  Widget build(BuildContext context) {
    final knivesAsync = ref.watch(knivesProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: knivesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(SsSpacing.s5_5),
            child: SsErrorBanner(message: 'Couldn\'t load knives.'),
          ),
          data: (allKnives) {
            final filtered = _applyFilter(allKnives);
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      SsSpacing.s5_5, 12, SsSpacing.s5_5, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SsKicker('Collection · ${allKnives.length}'),
                        const SizedBox(height: 6),
                        const Text(
                          'Knives',
                          style: TextStyle(
                            fontSize: SsFontSize.h1Lg,
                            fontWeight: FontWeight.w600,
                            color: SsColors.ink,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _FilterRow(
                          active: _filter,
                          onChange: (f) => setState(() => _filter = f),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (allKnives.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(SsSpacing.s5_5),
                      child: _BigAddKnifeCard(
                        onTap: () => context.push(AppRoutes.addKnife),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _KnifeCard(
                          knife: filtered[i],
                          onTap: () => context.go(
                            '${AppRoutes.knives}/${filtered[i].id}',
                          ),
                        ),
                        childCount: filtered.length,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                        SsSpacing.s5_5, 12, SsSpacing.s5_5, 24),
                    sliver: SliverToBoxAdapter(
                      child: _AddKnifeRow(
                        onTap: () => context.push(AppRoutes.addKnife),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<Knife> _applyFilter(List<Knife> all) {
    switch (_filter) {
      case _KnivesFilter.all:
        return all;
      case _KnivesFilter.recent:
        final now = DateTime.now().toUtc();
        return all
            .where((k) =>
                k.lastSharpenedAt != null &&
                now.difference(k.lastSharpenedAt!).inDays <= 30)
            .toList();
      case _KnivesFilter.western:
      case _KnivesFilter.japanese:
      case _KnivesFilter.folding:
        // TODO: requires a Knife.category enum field; out of scope this turn.
        return all;
    }
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.active, required this.onChange});
  final _KnivesFilter active;
  final ValueChanged<_KnivesFilter> onChange;

  @override
  Widget build(BuildContext context) {
    final entries = <(_KnivesFilter, String)>[
      (_KnivesFilter.all, 'All'),
      (_KnivesFilter.recent, 'Recent'),
      (_KnivesFilter.western, 'Western'),
      (_KnivesFilter.japanese, 'Japanese'),
      (_KnivesFilter.folding, 'Folding'),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (id, label) = entries[i];
          return SsFilterChip(
            label: label,
            selected: id == active,
            onTap: () => onChange(id),
          );
        },
      ),
    );
  }
}

class _KnifeCard extends StatelessWidget {
  const _KnifeCard({required this.knife, required this.onTap});
  final Knife knife;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final lastCopy = days == null ? 'New' : '${days}d';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: SsColors.surface,
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SsKnifePhoto(
                  height: 110,
                  radius: SsRadius.md2,
                  tone: knife.tone == KnifeTone.placeholder
                      ? SsKnifePhotoTone.muted
                      : SsKnifePhotoTone.regular,
                ),
                if (knife.lastSharpenedAt == null)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: SsStatusPill(label: 'NEW', tone: SsPillTone.brass),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              knife.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              knife.subLabel ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_fmtAngle(knife.targetAngle)}°',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.steelDeep,
                    fontWeight: FontWeight.w600,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
                Text(
                  lastCopy,
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtAngle(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _AddKnifeRow extends StatelessWidget {
  const _AddKnifeRow({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(
            color: SsColors.hairline2,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 18, color: SsColors.ink2),
            SizedBox(width: 8),
            Text(
              'Add a knife',
              style: TextStyle(
                fontSize: SsFontSize.btn,
                fontWeight: FontWeight.w600,
                color: SsColors.ink2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigAddKnifeCard extends StatelessWidget {
  const _BigAddKnifeCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline2, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, size: 28, color: SsColors.ink2),
            SizedBox(height: 8),
            Text(
              'Add your first knife',
              style: TextStyle(
                fontSize: SsFontSize.bodyLg,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Profiles, history, and target angles unlock from here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3.10: Run `flutter analyze`.** Expected clean.

- [ ] **Step 3.11: Verify on emulator.**
- Knives tab shows 5 cards, NEW pill on Spyderco (the only never-sharpened one), all knives in 2-col grid.
- Filter "Recent" reduces to those sharpened in last 30 days (Tojiro, Takeda, Shun, Wüsthof are within 30d? Wüsthof is 32d → excluded; should see 4).
- Tapping a card navigates into knife-detail placeholder (still placeholder until Task 4).
- "Add a knife" row at the bottom navigates to add-knife placeholder.
- Home still renders correctly after the refactor.

- [ ] **Step 3.12: Commit.**

```
git add lib/design_system/components/ lib/features/knives/knives_screen.dart lib/features/home/home_screen.dart
git commit -m "feat(turn-2): knives list + first wave of Ss component extraction"
```

---

## Task 4: Knife detail

**Files:**
- Modify: `lib/features/knives/knife_detail_screen.dart`
- Create: `lib/design_system/components/ss_list_card.dart` (after the second use lands here — Recent sessions row pattern)

Layout per `design/screens.md` § 05:
1. Top app bar: back / "KNIFE · 02" kicker / overflow (overflow shows "coming soon" snackbar).
2. Hero photo (`SsKnifePhoto`, height 200, `SsRadius.hero`).
3. Title block: name, sub-label, tag pills (steel name, bevel type, "Touch-up due" if overdue).
4. Spec strip — 3-col `SsCard`: Target / Lifetime strokes / Last.
5. Edge-condition card — sparkline of in-band fraction over time. Hidden if zero sessions.
6. Session log — list card, last 5 sessions for this knife. "See all" → not designed → snackbar.
7. CTA "Sharpen this knife" → snackbar (preSession not built this turn).

- [ ] **Step 4.1: Create `lib/design_system/components/ss_list_card.dart`.**

```dart
import 'package:flutter/material.dart';

import '../tokens.dart';
import 'ss_card.dart';

/// List card: an [SsCard] with rows separated by hairline dividers.
/// Pass [children] as already-built rows; each row should manage its own
/// internal padding (the card itself adds no row padding).
class SsListCard extends StatelessWidget {
  const SsListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, color: SsColors.hairline));
      rows.add(children[i]);
    }
    return SsCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SsRadius.card),
        child: Column(children: rows),
      ),
    );
  }
}
```

- [ ] **Step 4.2: Replace `knife_detail_screen.dart`.**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_section_header.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../history/history_models.dart';
import '../history/session_repository.dart';
import '../home/suggested_knife.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

class KnifeDetailScreen extends ConsumerWidget {
  const KnifeDetailScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final sessionsAsync = ref.watch(sessionsByKnifeProvider(knifeId));

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('Knife'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edit / archive — coming soon')),
            ),
          ),
        ],
      ),
      body: knivesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this knife.'),
        ),
        data: (knives) {
          final knife = knives.where((k) => k.id == knifeId).firstOrNull;
          if (knife == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Knife not found.'),
            );
          }
          return _Body(knife: knife, sessionsAsync: sessionsAsync);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.knife, required this.sessionsAsync});
  final Knife knife;
  final AsyncValue<List<Session>> sessionsAsync;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          SsSpacing.s5_5, 8, SsSpacing.s5_5, 96),
      children: [
        SsKnifePhoto(
          height: 200,
          radius: SsRadius.hero,
          tone: knife.tone == KnifeTone.placeholder
              ? SsKnifePhotoTone.muted
              : SsKnifePhotoTone.regular,
        ),
        const SizedBox(height: 16),
        Text(
          knife.name,
          style: const TextStyle(
            fontSize: SsFontSize.h2Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        if (knife.subLabel != null) ...[
          const SizedBox(height: 4),
          Text(
            knife.subLabel!,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
        ],
        const SizedBox(height: 12),
        _TagRow(knife: knife),
        const SizedBox(height: 20),
        _SpecStrip(knife: knife),
        const SizedBox(height: 20),
        sessionsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SsErrorBanner(message: 'Couldn\'t load sessions.'),
          data: (sessions) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sessions.isNotEmpty) ...[
                const SsSectionHeader(title: 'Edge condition'),
                const SizedBox(height: 12),
                _EdgeConditionCard(sessions: sessions),
                const SizedBox(height: 20),
              ],
              SsSectionHeader(
                title: 'Recent sessions',
                trailing: sessions.length > 5 ? 'See all' : null,
                onTrailing: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Filtered history — coming soon')),
                ),
              ),
              const SizedBox(height: 12),
              if (sessions.isEmpty)
                SsCard(
                  padding: const EdgeInsets.all(18),
                  child: const Text(
                    'First session coming up — sharpen this knife to start its log.',
                    style: TextStyle(
                      fontSize: SsFontSize.bodySm,
                      color: SsColors.inkMuted,
                    ),
                  ),
                )
              else
                SsListCard(
                  children: [
                    for (final s in sessions.take(5)) _SessionRow(session: s),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sharpening flow — coming soon')),
            ),
            child: const Text('Sharpen this knife'),
          ),
        ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final overdue = (daysSinceSharpened(knife) ?? 0) >= 14;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (knife.steel != null)
          SsStatusPill(label: knife.steel!, tone: SsPillTone.steel),
        SsStatusPill(
          label: knife.bevelType == BevelType.double ? 'Double bevel' : 'Single bevel',
          tone: SsPillTone.neutral,
        ),
        if (overdue)
          const SsStatusPill(label: 'Touch-up due', tone: SsPillTone.warn),
      ],
    );
  }
}

class _SpecStrip extends StatelessWidget {
  const _SpecStrip({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final last = knife.lastSharpenedAt;
    final lastCopy = last == null
        ? '—'
        : (DateTime.now().toUtc().difference(last).inDays == 0
            ? 'Today'
            : '${DateTime.now().toUtc().difference(last).inDays}d ago');
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _SpecCell(
              label: 'TARGET',
              value: '${_fmtAngle(knife.targetAngle)}°',
              mono: true,
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _SpecCell(
              label: 'LIFETIME',
              value: knife.lifetimeStrokes.toString(),
              mono: true,
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _SpecCell(label: 'LAST', value: lastCopy, mono: false),
          ],
        ),
      ),
    );
  }

  String _fmtAngle(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({required this.label, required this.value, required this.mono});
  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: SsFontSize.label,
              fontWeight: FontWeight.w600,
              color: SsColors.inkMuted,
              letterSpacing:
                  SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.label),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
              fontFamily: mono ? SsFontFamily.mono : SsFontFamily.ui,
              fontFeatures: mono ? SsFontFamily.monoFeatures : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _EdgeConditionCard extends StatelessWidget {
  const _EdgeConditionCard({required this.sessions});
  final List<Session> sessions;

  @override
  Widget build(BuildContext context) {
    // Reverse to chronological for plotting (oldest left → newest right).
    final series = sessions.reversed
        .map((s) => s.inBandFraction.clamp(0.0, 1.0))
        .toList();
    return SsCard(
      padding: const EdgeInsets.fromLTRB(SsSpacing.s4_5, 16, SsSpacing.s4_5, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'In-band % over time',
            style: TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(series: series),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '● ${sessions.length} sharpening ${sessions.length == 1 ? "pass" : "passes"}',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.brass,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.series});
  final List<double> series;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    final stroke = Paint()
      ..color = SsColors.steel
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = SsColors.brass..style = PaintingStyle.fill;

    final path = Path();
    for (var i = 0; i < series.length; i++) {
      final x = series.length == 1
          ? size.width / 2
          : (i / (series.length - 1)) * size.width;
      final y = size.height - (series[i] * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, stroke);
    for (var i = 0; i < series.length; i++) {
      final x = series.length == 1
          ? size.width / 2
          : (i / (series.length - 1)) * size.width;
      final y = size.height - (series[i] * size.height);
      canvas.drawCircle(Offset(x, y), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.series != series;
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final pct = (session.inBandFraction * 100).round();
    final pillTone = pct >= 85
        ? SsPillTone.good
        : pct >= 70
            ? SsPillTone.warn
            : SsPillTone.bad;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _relative(session.startedAt),
                      style: const TextStyle(
                        fontSize: SsFontSize.body,
                        fontWeight: FontWeight.w600,
                        color: SsColors.ink,
                      ),
                    ),
                    if (session.isPersonalBest) ...[
                      const SizedBox(width: 8),
                      const SsStatusPill(label: 'Best', tone: SsPillTone.brass),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.strokes} strokes · ${_dur(session.duration)}',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SsStatusPill(label: '$pct%', tone: pillTone, mono: true),
        ],
      ),
    );
  }

  String _relative(DateTime when) {
    final diff = DateTime.now().toUtc().difference(when);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  String _dur(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}
```

- [ ] **Step 4.3: Refactor Home's `_RecentSessionsCard` to use `SsListCard`.**

In `lib/features/home/home_screen.dart`, replace the `Container` wrapping the recent-sessions rows with `SsListCard(children: [for (final s in visible) _SessionRow(session: s)])`. Removes the local divider loop.

- [ ] **Step 4.4: Run `flutter analyze`.** Expected clean.

- [ ] **Step 4.5: Verify on emulator.**
- Tap a knife on Home or Knives → detail screen opens.
- Hero photo, title, sub-label, steel/bevel/Touch-up pills render.
- Spec strip shows target / lifetime / last with mono numerals.
- Edge-condition sparkline appears for knives with sessions; Spyderco (no sessions) hides the card and shows "First session coming up" copy.
- Session list shows last 5 with "Best" pill on session s-001 (Tojiro).
- Back arrow returns to source list (Home or Knives).

- [ ] **Step 4.6: Commit.**

```
git add lib/features/knives/knife_detail_screen.dart lib/design_system/components/ss_list_card.dart lib/features/home/home_screen.dart
git commit -m "feat(knives): knife detail screen + SsListCard"
```

---

## Task 5: Add / Edit knife

**Files:**
- Modify: `lib/features/knives/add_knife_screen.dart`

This is the most form-heavy screen. State is held in a `ConsumerStatefulWidget`. Editing prefills via `KnifeRepository.getById(...)`. Save calls `KnifeRepository.save(...)` then `context.pop()`.

Layout per `design/screens.md` § 06:
1. App bar: Cancel (left) / "NEW KNIFE" or "EDIT KNIFE" kicker (center) / Save (right, disabled when invalid).
2. Photo capture slot — dashed-border `SsCard` with camera icon. Tap → `'Photo picker — coming soon'` snackbar.
3. Form card with rows: Name (required), Brand/Sub-label (free text), Length (number), Steel.
4. Target bevel angle hero — large numeric, − / + steppers, preset chips (12, 15, 17.5, 20, 22, 25, 30°), bevel-type segmented control (Double / Single).
5. Notes free-text field.
6. CTA "Save knife" (mirrors the app-bar Save).

- [ ] **Step 5.1: Replace `add_knife_screen.dart`.**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

class AddKnifeScreen extends ConsumerStatefulWidget {
  const AddKnifeScreen({super.key, this.editingKnifeId});

  final String? editingKnifeId;

  @override
  ConsumerState<AddKnifeScreen> createState() => _AddKnifeScreenState();
}

class _AddKnifeScreenState extends ConsumerState<AddKnifeScreen> {
  static const _presets = <double>[12, 15, 17.5, 20, 22, 25, 30];
  static const _angleMin = 5.0;
  static const _angleMax = 40.0;
  static const _angleStep = 0.5;

  final _nameCtrl = TextEditingController();
  final _subCtrl = TextEditingController();
  final _steelCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  double _angle = 15.0;
  BevelType _bevel = BevelType.double;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.editingKnifeId == null) {
      _loaded = true;
    } else {
      _prefill();
    }
    _nameCtrl.addListener(() => setState(() {}));
  }

  Future<void> _prefill() async {
    final repo = ref.read(knifeRepositoryProvider);
    final existing = await repo.getById(widget.editingKnifeId!);
    if (!mounted) return;
    if (existing != null) {
      _nameCtrl.text = existing.name;
      _subCtrl.text = existing.subLabel ?? '';
      _steelCtrl.text = existing.steel ?? '';
      _lengthCtrl.text = existing.lengthInches?.toString() ?? '';
      _notesCtrl.text = existing.notes ?? '';
      _angle = existing.targetAngle;
      _bevel = existing.bevelType;
    }
    setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subCtrl.dispose();
    _steelCtrl.dispose();
    _lengthCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _isValid => _nameCtrl.text.trim().isNotEmpty;
  bool get _editing => widget.editingKnifeId != null;

  Future<void> _save() async {
    if (!_isValid) return;
    final repo = ref.read(knifeRepositoryProvider);
    final id = widget.editingKnifeId ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final existing = _editing ? await repo.getById(id) : null;
    final knife = Knife(
      id: id,
      name: _nameCtrl.text.trim(),
      subLabel: _subCtrl.text.trim().isEmpty ? null : _subCtrl.text.trim(),
      type: existing?.type,
      lengthInches: double.tryParse(_lengthCtrl.text.trim()),
      steel: _steelCtrl.text.trim().isEmpty ? null : _steelCtrl.text.trim(),
      targetAngle: _angle,
      bevelType: _bevel,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      photoPath: existing?.photoPath,
      tone: existing?.tone ?? KnifeTone.regular,
      lastSharpenedAt: existing?.lastSharpenedAt,
      lifetimeStrokes: existing?.lifetimeStrokes ?? 0,
      createdAt: existing?.createdAt ?? DateTime.now().toUtc(),
    );
    await repo.save(knife);
    if (!mounted) return;
    context.pop();
  }

  void _nudge(double delta) {
    setState(() {
      final next = (_angle + delta).clamp(_angleMin, _angleMax);
      _angle = (next * 2).round() / 2; // snap to 0.5
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: TextButton(
          onPressed: () => context.pop(),
          child: const Text('Cancel'),
        ),
        leadingWidth: 84,
        title: SsKicker(_editing ? 'Edit knife' : 'New knife'),
        actions: [
          TextButton(
            onPressed: _isValid ? _save : null,
            child: Text(
              'Save',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _isValid ? SsColors.steelDeep : SsColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            SsSpacing.s5_5, 8, SsSpacing.s5_5, 24),
        children: [
          _PhotoSlot(),
          const SizedBox(height: 18),
          _FormCard(
            children: [
              _FormField(label: 'Name', controller: _nameCtrl, hint: 'Tojiro Petty'),
              _FormField(
                  label: 'Description', controller: _subCtrl, hint: 'Petty 6" · VG-10'),
              _FormField(
                  label: 'Length (in)',
                  controller: _lengthCtrl,
                  hint: '6.0',
                  keyboard: TextInputType.number),
              _FormField(label: 'Steel', controller: _steelCtrl, hint: 'VG-10'),
            ],
          ),
          const SizedBox(height: 18),
          _AngleHero(
            angle: _angle,
            onMinus: () => _nudge(-_angleStep),
            onPlus: () => _nudge(_angleStep),
          ),
          const SizedBox(height: 12),
          _PresetRow(
            angle: _angle,
            onPick: (v) => setState(() => _angle = v),
          ),
          const SizedBox(height: 16),
          _BevelSegment(
            value: _bevel,
            angle: _angle,
            onChanged: (v) => setState(() => _bevel = v),
          ),
          const SizedBox(height: 18),
          SsCard(
            padding: const EdgeInsets.all(SsSpacing.s4_5),
            child: TextField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Notes (optional)',
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isValid ? _save : null,
              child: Text(_editing ? 'Save changes' : 'Save knife'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo picker — coming soon')),
      ),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline2, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.camera_alt_outlined, color: SsColors.ink2),
            SizedBox(height: 6),
            Text(
              'Add a photo',
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w600,
                color: SsColors.ink2,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Camera · Library · Skip',
              style: TextStyle(fontSize: SsFontSize.caption, color: SsColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, color: SsColors.hairline));
      rows.add(children[i]);
    }
    return SsCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SsRadius.card),
        child: Column(children: rows),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboard;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: SsKicker(label),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: SsFontSize.body),
            ),
          ),
        ],
      ),
    );
  }
}

class _AngleHero extends StatelessWidget {
  const _AngleHero({
    required this.angle,
    required this.onMinus,
    required this.onPlus,
  });
  final double angle;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final fmt = angle.truncateToDouble() == angle
        ? angle.toStringAsFixed(0)
        : angle.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      child: Row(
        children: [
          _RoundButton(icon: Icons.remove, onTap: onMinus),
          Expanded(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmt,
                    style: TextStyle(
                      fontSize: SsFontSize.display,
                      fontWeight: FontWeight.w600,
                      color: SsColors.ink,
                      fontFamily: SsFontFamily.mono,
                      fontFeatures: SsFontFamily.monoFeatures,
                      letterSpacing: SsTracking.absoluteFor(
                          SsTracking.tight3, SsFontSize.display),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      '°',
                      style: TextStyle(
                        fontSize: SsFontSize.h2Lg,
                        color: SsColors.inkMuted,
                        fontFamily: SsFontFamily.mono,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _RoundButton(icon: Icons.add, onTap: onPlus),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: SsColors.surfaceSunk,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: SsColors.ink),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow({required this.angle, required this.onPick});
  final double angle;
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    final presets = _AddKnifeScreenState._presets;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in presets)
          SsFilterChip(
            label: '${p.truncateToDouble() == p ? p.toStringAsFixed(0) : p.toStringAsFixed(1)}°',
            selected: (p - angle).abs() < 0.01,
            onTap: () => onPick(p),
          ),
      ],
    );
  }
}

class _BevelSegment extends StatelessWidget {
  const _BevelSegment({
    required this.value,
    required this.angle,
    required this.onChanged,
  });
  final BevelType value;
  final double angle;
  final ValueChanged<BevelType> onChanged;

  @override
  Widget build(BuildContext context) {
    final helper = value == BevelType.double
        ? 'Double bevel · inclusive ≈ ${(angle * 2).toStringAsFixed(0)}°'
        : 'Single bevel';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: SsColors.surfaceSunk,
            borderRadius: BorderRadius.circular(SsRadius.card),
          ),
          child: Row(
            children: [
              _BevelChoice(
                label: 'Double',
                selected: value == BevelType.double,
                onTap: () => onChanged(BevelType.double),
              ),
              _BevelChoice(
                label: 'Single',
                selected: value == BevelType.single,
                onTap: () => onChanged(BevelType.single),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            helper,
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _BevelChoice extends StatelessWidget {
  const _BevelChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? SsColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(SsRadius.md2),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: SsFontSize.btn,
                fontWeight: FontWeight.w600,
                color: selected ? SsColors.ink : SsColors.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 5.2: `flutter analyze`.** Expected clean.

- [ ] **Step 5.3: Verify on emulator.**
- From Knives → "Add a knife" opens modal with empty form. Save disabled. Type a name → Save enables.
- Stepper buttons nudge angle by 0.5°, clamped 5–40.
- Preset chips snap to value, highlight active.
- Segmented control toggles double/single, helper line updates.
- Save creates a new knife → modal pops, new knife appears at top of Knives list (it's the most-recently-added).
- From a knife detail, an Edit affordance isn't built this turn (overflow shows snackbar) — but verify edit by navigating to `/add-knife?editId=k-tojiro-petty` directly: form prefills, Save updates the existing knife.

(There is no UI path to enter edit mode this turn — the kickoff says "Edit button navigates to the existing add/edit route with the editing param" on Knife detail. Add a tiny "Edit" `TextButton` to the Knife detail app bar in the next step rather than the overflow.)

- [ ] **Step 5.4: Add an explicit Edit affordance on Knife detail.**

In `lib/features/knives/knife_detail_screen.dart`, replace the overflow `IconButton` with a `TextButton`:

```dart
actions: [
  TextButton(
    onPressed: () => context.push(
      '${AppRoutes.addKnife}?editId=$knifeId',
    ),
    child: const Text('Edit'),
  ),
],
```

Re-verify: tapping Edit on a knife detail opens the modal prefilled.

- [ ] **Step 5.5: Commit.**

```
git add lib/features/knives/add_knife_screen.dart lib/features/knives/knife_detail_screen.dart
git commit -m "feat(knives): add/edit knife form with preset angles, bevel toggle, edit entry"
```

---

## Task 6: Settings

**Files:**
- Create: `lib/features/settings/settings_state.dart`
- Modify: `lib/features/settings/settings_screen.dart`

The kickoff calls for a single Riverpod-managed local state holder for: haptic intensity, LED brightness, audio toggle, units, theme. Plus the design's reminders/data sub-rows that are "coming soon" snackbars.

- [ ] **Step 6.1: Create `lib/features/settings/settings_state.dart`.**

Simple `Notifier<SettingsState>` exposing `setX(...)` methods. No persistence — session-scoped per kickoff.

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SsUnits { degrees, gradians }
enum SsHapticIntensity { off, light, medium, strong }

class SettingsState {
  const SettingsState({
    this.units = SsUnits.degrees,
    this.haptic = SsHapticIntensity.light,
    this.ledBrightness = 0.6,
    this.audioCues = true,
    this.touchupReminders = true,
    this.weeklyRecap = true,
    this.keepAwake = true,
  });

  final SsUnits units;
  final SsHapticIntensity haptic;
  final double ledBrightness; // 0.0..1.0
  final bool audioCues;
  final bool touchupReminders;
  final bool weeklyRecap;
  final bool keepAwake;

  SettingsState copyWith({
    SsUnits? units,
    SsHapticIntensity? haptic,
    double? ledBrightness,
    bool? audioCues,
    bool? touchupReminders,
    bool? weeklyRecap,
    bool? keepAwake,
  }) {
    return SettingsState(
      units: units ?? this.units,
      haptic: haptic ?? this.haptic,
      ledBrightness: ledBrightness ?? this.ledBrightness,
      audioCues: audioCues ?? this.audioCues,
      touchupReminders: touchupReminders ?? this.touchupReminders,
      weeklyRecap: weeklyRecap ?? this.weeklyRecap,
      keepAwake: keepAwake ?? this.keepAwake,
    );
  }
}

class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setUnits(SsUnits v) => state = state.copyWith(units: v);
  void setHaptic(SsHapticIntensity v) => state = state.copyWith(haptic: v);
  void setLedBrightness(double v) => state = state.copyWith(ledBrightness: v);
  void setAudioCues(bool v) => state = state.copyWith(audioCues: v);
  void setTouchupReminders(bool v) => state = state.copyWith(touchupReminders: v);
  void setWeeklyRecap(bool v) => state = state.copyWith(weeklyRecap: v);
  void setKeepAwake(bool v) => state = state.copyWith(keepAwake: v);
}

final settingsProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
```

- [ ] **Step 6.2: Replace `settings_screen.dart`.**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import 'settings_state.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 12, SsSpacing.s5_5, 32),
          children: [
            const SsKicker('Account'),
            const SizedBox(height: 6),
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: SsFontSize.h1Lg,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            const _ProfileCard(),
            const SizedBox(height: 14),
            const _DeviceCard(),
            const SizedBox(height: 22),
            _Group(
              title: 'Sharpening',
              rows: [
                _SelectRow(
                  label: 'Units',
                  value: s.units == SsUnits.degrees ? 'Degrees' : 'Gradians',
                  onTap: () => _comingSoon(context, 'Units picker'),
                ),
                _ToggleRow(
                  label: 'Audio cues',
                  value: s.audioCues,
                  onChanged: ctrl.setAudioCues,
                ),
                _SelectRow(
                  label: 'Haptics',
                  value: _hapticLabel(s.haptic),
                  onTap: () => _comingSoon(context, 'Haptics picker'),
                ),
                _SliderRow(
                  label: 'LED brightness',
                  value: s.ledBrightness,
                  onChanged: ctrl.setLedBrightness,
                ),
                _ToggleRow(
                  label: 'Keep screen awake',
                  value: s.keepAwake,
                  onChanged: ctrl.setKeepAwake,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'Reminders',
              rows: [
                _ToggleRow(
                  label: 'Touch-up reminders',
                  value: s.touchupReminders,
                  onChanged: ctrl.setTouchupReminders,
                ),
                _ToggleRow(
                  label: 'Weekly recap',
                  value: s.weeklyRecap,
                  onChanged: ctrl.setWeeklyRecap,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'Data',
              rows: [
                _NavRow(label: 'Export', onTap: () => _comingSoon(context, 'Data export')),
                _NavRow(label: 'Apple Health', onTap: () => _comingSoon(context, 'Health integration')),
                _NavRow(label: 'Backup', onTap: () => _comingSoon(context, 'Backup')),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'About',
              rows: [
                _NavRow(label: 'Help', onTap: () => _comingSoon(context, 'Help')),
                _NavRow(label: 'Feedback', onTap: () => _comingSoon(context, 'Feedback')),
                _NavRow(label: 'Privacy', onTap: () => _comingSoon(context, 'Privacy')),
                _NavRow(label: 'Firmware update', onTap: () => _comingSoon(context, 'Firmware update')),
              ],
            ),
            const SizedBox(height: 28),
            const Center(
              child: Text(
                'Sharpening Sherpa · v1.0.0 (1)',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hapticLabel(SsHapticIntensity h) => switch (h) {
        SsHapticIntensity.off => 'Off',
        SsHapticIntensity.light => 'Light',
        SsHapticIntensity.medium => 'Medium',
        SsHapticIntensity.strong => 'Strong',
      };

  void _comingSoon(BuildContext c, String name) {
    ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(content: Text('$name — coming soon')),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Row(
        children: [
          Container(
            width: SsSpacing.s13,
            height: SsSpacing.s13,
            decoration: const BoxDecoration(
              gradient: SsGradient.steelCard,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              'BS',
              style: TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.parchment,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You',
                  style: TextStyle(
                    fontSize: SsFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Apprentice · 14 sessions logged',
                  style: TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SsStatusPill(label: 'L2', tone: SsPillTone.brass),
        ],
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final battery = ref.watch(batteryLevelProvider).valueOrNull;
    final connected = connection == BleConnectionState.connected;

    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: SsColors.steelTint,
                  borderRadius: BorderRadius.circular(SsRadius.md2),
                ),
                child: const Icon(Icons.bluetooth, color: SsColors.steelDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sherpa Mark I',
                      style: TextStyle(
                        fontSize: SsFontSize.body,
                        fontWeight: FontWeight.w600,
                        color: SsColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      connected ? 'Connected' : 'Disconnected',
                      style: TextStyle(
                        fontSize: SsFontSize.caption,
                        color: connected ? SsColors.signalGood : SsColors.signalBad,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                battery == null ? '—' : '$battery%',
                style: const TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink2,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: SsColors.hairline),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(AppRoutes.recalibrate),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    'Recalibrate device',
                    style: TextStyle(
                      fontSize: SsFontSize.body,
                      color: SsColors.ink,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: SsColors.inkSoft),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SsKicker(title),
        const SizedBox(height: 8),
        SsListCard(children: rows),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                color: SsColors.ink,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: SsColors.parchment,
            activeTrackColor: SsColors.steelDeep,
          ),
        ],
      ),
    );
  }
}

class _SelectRow extends StatelessWidget {
  const _SelectRow({
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: SsColors.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: SsColors.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                color: SsColors.ink,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value,
              onChanged: onChanged,
              activeColor: SsColors.steelDeep,
              inactiveColor: SsColors.hairline2,
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
                fontFamily: SsFontFamily.mono,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6.3: `flutter analyze`.** Expected clean.

- [ ] **Step 6.4: Verify on emulator.**
- Settings tab renders profile/device cards + four groups.
- Toggling switches updates state and visually flips. Slider moves. Picker rows show snackbar.
- "Recalibrate device" navigates to the existing standalone calibration placeholder.

- [ ] **Step 6.5: Commit.**

```
git add lib/features/settings/
git commit -m "feat(settings): real Settings screen with session-scoped state holder"
```

---

## Task 7: Final pass — analyze, run, verify, write turn-2 report

**Files:**
- Create: `docs/turn-reports/turn-2.md`

- [ ] **Step 7.1: `flutter analyze`.** Expected: zero issues.

- [ ] **Step 7.2: Cold-launch on Android emulator.**

```
flutter run -d <emulator-id>
```

Manual smoke pass — golden path:
1. App lands on Home with seed data; suggested-knife card renders.
2. Tap a knife on the strip → Knife detail. Back returns to Home.
3. Switch to Knives tab → 5-knife grid + filters.
4. Tap a knife → detail. Tap Edit → Add-knife modal prefilled. Cancel.
5. From Knives, tap "Add a knife" → modal. Fill name, save → returns to list with new knife.
6. Switch to History tab → still placeholder (non-goal).
7. Switch to Settings → toggles flip, slider moves, "coming soon" snackbars fire.
8. Settings → Recalibrate device → standalone calibration placeholder. Back.

Watch the console for any exceptions during navigation (especially `go_router` route-not-found from typos).

- [ ] **Step 7.3: Write `docs/turn-reports/turn-2.md`.**

Use this skeleton:

```markdown
# Turn 2 report — Static screens batch 1

## File tree

### Created
- lib/features/knives/knives_fixtures.dart
- lib/features/home/suggested_knife.dart
- lib/features/settings/settings_state.dart
- lib/design_system/components/ss_card.dart
- lib/design_system/components/ss_list_card.dart
- lib/design_system/components/ss_knife_photo.dart
- lib/design_system/components/ss_status_pill.dart
- lib/design_system/components/ss_filter_chip.dart
- lib/design_system/components/ss_kicker.dart
- lib/design_system/components/ss_section_header.dart
- lib/design_system/components/ss_error_banner.dart
- docs/plans/turn-2.md  (this turn's plan)
- docs/turn-reports/turn-2.md  (this report)

### Modified
- lib/main.dart  (seeded ProviderScope overrides)
- lib/features/home/home_screen.dart  (full replacement)
- lib/features/knives/knives_screen.dart  (full replacement)
- lib/features/knives/knife_detail_screen.dart  (full replacement)
- lib/features/knives/add_knife_screen.dart  (full replacement)
- lib/features/settings/settings_screen.dart  (full replacement)

### Deleted
- lib/features/home/connection_status_card.dart  (absorbed into Home device-status row)

## Components extracted and where they're used

| Component | Used in |
|---|---|
| SsCard | Home, Knife detail, Add knife, Settings (≥4) |
| SsListCard | Home (recent sessions), Knife detail (session log), Settings (every group) |
| SsKnifePhoto | Home (strip), Knives list, Knife detail |
| SsStatusPill | Home (% pill), Knives list (NEW), Knife detail (steel/bevel/Best/%/Touch-up), Settings (L2) |
| SsFilterChip | Knives list, Add knife (preset angles) |
| SsKicker | Knives list, Knife detail, Add knife, Settings |
| SsSectionHeader | Home, Knife detail |
| SsErrorBanner | Home, Knives list, Knife detail |

## Decisions made beyond the kickoff

- **Suggested-knife heuristic:** most-overdue ≥14d, else most-recently-sharpened. Hides `lastSharpenedAt == null` knives from suggestion to keep the CTA semantically about *continuing* rather than *starting*.
- **Add-knife angle range = 5–40°.** The Knife model already declares this range; pre-session's tighter 8–30 stays a session-config concern.
- **Knife detail "edge condition" sparkline plots in-band-% per session,** not the prototype's synthetic decay curve. Real, monotone-trending data; matches the visual intent without inventing a metric.
- **Knife list filter chips:** All & Recent functional; Western/Japanese/Folding visual-only. Adding categorical filtering needs a `Knife.category` enum that's out of scope this turn.
- **Settings state is session-scoped via Riverpod NotifierProvider** — no persistence (per kickoff).
- **`connection_status_card.dart` deleted** rather than refactored — its content lives inline in the Home device-status row, which is one screen-line; keeping a separate file would invent a generic that has only one caller.
- **`comingSoon` snackbars** for every unwired affordance (settings rows, hero CTA, knife detail overflow, photo picker, edit-archive-delete actions). Predictable behavior over silent dead taps.

## Deviations from the kickoff

- **Filter chips on Knives are not all functional** (3 of 5 are visual-only). Deviation reason: implementing them would require a `Knife.category` model field, which the kickoff didn't authorize. Documented inline with a TODO.
- **No tests added** (matches kickoff non-goal).

## Recommended scope for turn 3

1. Session flow screens — Pre-session, Calibration, Sharpen, Summary. Pre-session can reuse the Add-knife stepper widgets cleanly. Sharpen needs the bespoke arc-dial + glance-bar work flagged in `design/translation-notes.md` § 09.
2. History screen with heatmap + grouped list.
3. Mock BLE data wiring so Sharpen has live-feeling angle data without real hardware.

## Concerns that may bite later

- **`KnifeRepository` ordering in `watchAll()` doesn't match the Knife list's expected "newest-first by createdAt".** It sorts by `lastSharpenedAt ?? createdAt`. For brand-new knives this works; if a long-untouched knife is later sharpened it jumps to the top. Not a bug today but flag it for the drift-backed implementation.
- **The Sharpen screen's dial is non-trivial.** Plan time for the arc-dial CustomPainter.
- **The seed fixtures emit on first Stream listen.** When drift lands, ProviderScope overrides will need rework — currently `main.dart` over-rides both repository providers. The drift switch should swap the override list, not delete it.
- **Edit knife affordance lives on Knife detail's app bar, not in an overflow.** Keeping it visible matches an iOS-form pattern, but the design's overflow dot is now unused. Confirm with design before turn 3.
- **`comingSoon` everywhere is fine for a static turn but accrues UX debt.** Track which rows still need real destinations.
```

(Replace the bullet list under "Decisions" / "Deviations" with whatever you actually did — the skeleton mirrors what this plan prescribes.)

- [ ] **Step 7.4: Final commit.**

```
git add docs/plans/turn-2.md docs/turn-reports/turn-2.md
git commit -m "docs: turn-2 plan + stop report"
```

- [ ] **Step 7.5: Stop. Do not start session-flow or history work.** Per kickoff stop-and-report.

---

## Self-review checklist (run before claiming done)

- All five screens render with seed data on cold launch.
- `flutter analyze` is clean.
- Every nav callout in `design/flow.md` for the in-scope screens is wired (or routed to a snackbar with rationale).
- Every component listed in the file structure exists and is used in ≥2 places.
- The turn-2 report exists at `docs/turn-reports/turn-2.md` and lists actual decisions, not the skeleton's placeholder bullets.
- No new top-level dependencies added.
- No drift / no real-camera / no dark-theme / no tests / no session-flow / no history / no onboarding work touched.
