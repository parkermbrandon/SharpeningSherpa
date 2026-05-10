# Sharpening Sherpa

Mobile companion for the Sharpening Sherpa Bluetooth knife sharpening
trainer device. The trainer (Adafruit Feather nRF52840 Sense + LSM6DS3TR-C
IMU) magnetically attaches to a knife and reports bevel angle in real
time over BLE; this app pairs with it to provide configuration, real-time
visual / haptic feedback, and session tracking.

Firmware is not yet written — the GATT contract in
`lib/services/ble/gatt_constants.dart` is tentative and `RealBleService`
is a stub. During development the app runs against `MockBleService`,
which emits a synthetic angle stream.

## Stack

- Flutter (Dart, latest stable)
- Riverpod 2.x for state
- go_router for navigation
- flutter_blue_plus for BLE (mock-only at the moment)
- Freezed for immutable models
- drift for local persistence — TODO in turn 2

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

The codegen step generates the `*.freezed.dart` files for the Knife and
Session models. Re-run after editing any `@freezed`-annotated class.

## Run

iOS simulator:

```bash
flutter run -d ios
```

Android emulator or device:

```bash
flutter run -d android
```

The app launches at the Home tab; the placeholder card on Home shows the
mock BLE connection state, live angle reading, and battery percentage —
this is the end-to-end smoke check. Real screens land in turn 2.

## Project layout

```
lib/
  main.dart                       # ProviderScope + SharpeningSherpaApp
  app.dart                        # MaterialApp.router + theme
  design_system/
    tokens.dart                   # color / type / spacing / radius / shadow
    theme.dart                    # ThemeData built from tokens
    components/                   # shared widgets (placeholder for now)
  features/
    home/                         # 03 Home (placeholder + connection card)
    knives/                       # 04, 05, 06 + Knife model + repository
    sharpening/                   # 07, 08, 09, 10 placeholders
    history/                      # 11 + Session model + repository
    settings/                     # 12 placeholder
    onboarding/                   # 01, 02 placeholders
  services/
    ble/
      ble_service.dart            # abstract BleService
      mock_ble_service.dart       # synthetic stream
      real_ble_service.dart       # flutter_blue_plus stub
      gatt_constants.dart         # UUIDs + codecs
      ble_providers.dart          # Riverpod providers
  persistence/
    app_database.dart             # drift placeholder (turn 2)
  routing/
    app_router.dart               # go_router config
    app_shell.dart                # bottom-tab scaffold
```

## Design

The full handoff lives in `design/`:

1. `design/README.md` — orientation
2. `design/translation-notes.md` — porting guidance
3. `design/tokens.md` + `design/tokens.css` — design tokens (mirrored in
   `lib/design_system/tokens.dart`)
4. `design/components.md` + `design/ui.jsx` — component contracts
5. `design/screens.md` — per-screen specs and data needs
6. `design/flow.md` — navigation graph

## Turn-by-turn

`docs/turn-1-kickoff.md` defines what shipped in this turn and the
non-goals. Per-turn kickoffs land in the same folder.
