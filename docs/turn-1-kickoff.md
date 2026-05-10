# Turn 1: Project foundation

Read `CLAUDE.md` and the `design/` folder before doing anything. If any
referenced file is missing, stop and tell me.

## Goal

Stand up the Flutter project foundation: scaffolding, design tokens,
navigation skeleton, BLE abstraction with a working mock, and repository
interfaces with in-memory stubs. **Do not build any real screens yet.**

## Definition of done

1. **Flutter project scaffolds and runs.** `flutter analyze` clean,
   `flutter run` launches without error on iOS simulator or Android emulator.
2. **Dependencies added** to `pubspec.yaml`: `flutter_riverpod`,
   `go_router`, `flutter_blue_plus`, `freezed_annotation`, `freezed` (dev),
   `build_runner` (dev), `json_annotation`, `json_serializable` (dev).
   List `drift` and `drift_dev` as TODO comments — don't add yet.
3. **Folder structure** matches the layout in `CLAUDE.md`.
4. **Design tokens translated.** Read `design/tokens.css` and
   `design/tailwind.config.js`. Translate every token to Dart in
   `lib/design_system/tokens.dart` as `static const` values, preserving
   semantic names (`parchment`, `signalGood`, `inkPrimary`, etc.). Build
   `ThemeData` from these in `lib/design_system/theme.dart`. Light theme
   only for now; note dark theme as TODO.
5. **Navigation skeleton.** Read `design/flow.md`. Configure `go_router`
   with a route for every screen referenced. Each destination is a
   placeholder widget showing the screen name in large text. Tab bar /
   nested stack hierarchy should match the flow document.
6. **BLE service interface.** Define abstract `BleService` in
   `lib/services/ble/ble_service.dart`. It must expose, at minimum:
   - `Future<void> connect()` / `Future<void> disconnect()`
   - `Stream<double> angleStream` (degrees as double, post-decode)
   - `Future<void> setTargetAngle(double degrees)`
   - `Future<void> setToleranceBand(double degrees)`
   - `Future<void> sendCalibrationCommand(CalibrationCommand cmd)`
   - `Stream<SessionState> sessionStateStream`
   - `Stream<int> batteryLevelStream` (percentage)
   - `Stream<ConnectionState> connectionStateStream`
   Use Freezed-style enums or sealed classes for `SessionState`,
   `CalibrationCommand`, `ConnectionState`.
7. **Mock implementation.** `MockBleService` emits a slow sine wave around
   a configurable target angle (default 20°) with realistic noise (~0.3°
   stddev), at ~50 Hz. Battery starts at 87 and decreases by 1 every 60s.
   `connect()` completes after 1s and flips connection state to connected.
   All other methods return realistic stubbed responses.
8. **Real implementation stub.** `RealBleService` implements the same
   interface but every method throws `UnimplementedError` with a TODO
   comment.
9. **Riverpod providers** in `lib/services/ble/ble_providers.dart`:
   - `bleServiceProvider` — `Provider<BleService>`, defaults to
     `MockBleService`. Override-able for testing.
   - `angleStreamProvider` — `StreamProvider<double>`
   - `connectionStateProvider` — `StreamProvider<ConnectionState>`
   - `batteryLevelProvider` — `StreamProvider<int>`
   - `sessionStateProvider` — `StreamProvider<SessionState>`
10. **Connection status widget** placed on the home screen placeholder.
    Shows: connection state (text), current angle live to 0.1°, battery %.
    Purpose: confirm BLE data flow end-to-end before any real UI work.
11. **Repository interfaces** in their feature folders:
    - `KnifeRepository` (knives feature): `getAll()`, `getById(id)`,
      `save(knife)`, `delete(id)`. Stub with in-memory list.
    - `SessionRepository` (history feature): `getAll()`, `getByKnife(id)`,
      `save(session)`. Stub with in-memory list.
    Define `Knife` and `Session` models with Freezed based on data
    requirements in `design/screens.md`. Run code generation.
12. **GATT constants** in `lib/services/ble/gatt_constants.dart` — all
    UUIDs and protocol constants from `CLAUDE.md`, with comments noting
    the contract is tentative.
13. **README.md** updated with: project description (one paragraph),
    setup instructions (`flutter pub get`, build_runner command), how to
    run on iOS/Android, where to find the design system docs.

## Non-goals (do not do these in this turn)

- Do not build any of the 13 screens beyond placeholder text
- Do not implement Drift / persistence (repos stay in-memory stubs)
- Do not build the live sharpening view's angle visualization
- Do not integrate real BLE (`RealBleService` stays stubbed)
- Do not add tests
- Do not add auth, accounts, or backend
- Do not add libraries beyond what's listed without asking
- Do not optimize or polish

## Stop & report

When done, stop and produce a report covering:
- File tree of what was created
- Any decisions made that weren't specified, with rationale
- Any deviations from this prompt, with rationale
- Recommended scope for turn 2
- Any concerns about the foundation that might bite us later

Do not begin building real screens. Wait for turn 2.