# Sharpening Sherpa

## What this is

A mobile companion app for a Bluetooth-connected knife sharpening trainer
device. The device magnetically attaches to a knife, measures bevel angle
in real time via an IMU, and this app pairs with it to provide configuration,
real-time visual/haptic feedback, and session tracking.

Hardware: Adafruit Feather nRF52840 Sense (nRF52840 + LSM6DS3TR-C 6-axis IMU).
Firmware is not yet written; the GATT contract below is tentative and will
be confirmed when firmware lands.

## Stack

- **Framework:** Flutter (Dart, latest stable)
- **State management:** Riverpod 2.x (`flutter_riverpod`). `riverpod_generator`
  is welcome where it improves clarity, not required.
- **Routing:** `go_router`
- **BLE:** `flutter_blue_plus`
- **Persistence:** `drift` (SQLite ORM). All data access goes through
  repository interfaces; concrete drift implementations come in a later turn.
- **Models:** `freezed` for immutable data classes
- **Min SDK:** iOS 14+, Android API 24+

## Project conventions

- **Project name:** `sharpening_sherpa`
- **Bundle/package prefix:** `com.brandonparker.sharpeningsherpa`

### Folder structure
lib/
main.dart
app.dart                          # MaterialApp + theme + router
design_system/
tokens.dart                     # color/spacing/typography tokens
theme.dart                      # ThemeData built from tokens
components/                     # shared widgets matching ui.jsx
features/
home/
knives/
sharpening/                     # pre-session, calibration, live, post
history/
settings/
onboarding/
services/
ble/
ble_service.dart              # abstract interface
mock_ble_service.dart         # synthetic data
real_ble_service.dart         # stub for now
gatt_constants.dart           # UUIDs + protocol constants
ble_providers.dart
persistence/
app_database.dart             # drift placeholder
routing/
app_router.dart                 # go_router config

Feature folders contain `*_screen.dart`, `*_providers.dart`,
`*_models.dart`, `*_repository.dart` as needed.

### Naming

- Files: `snake_case.dart`
- Classes/types: `PascalCase`
- Variables/functions: `camelCase`
- Constants: `lowerCamelCase` (Dart convention)
- Riverpod providers: suffix with `Provider` (e.g., `angleStreamProvider`)

## GATT contract (tentative)

Service: Sharpening Sherpa Trainer
- **Service UUID:** `f7a30001-9c8e-4a4a-8e3a-7d3f8f5b1a01`
- **Angle Stream** (`f7a30002-9c8e-4a4a-8e3a-7d3f8f5b1a01`):
  notify, int16 big-endian, degrees × 100, ~50 Hz
- **Target Angle** (`f7a30003-9c8e-4a4a-8e3a-7d3f8f5b1a01`):
  read/write, int16 big-endian, degrees × 100
- **Tolerance Band** (`f7a30004-9c8e-4a4a-8e3a-7d3f8f5b1a01`):
  read/write, uint8, degrees × 10
- **Calibration Command** (`f7a30005-9c8e-4a4a-8e3a-7d3f8f5b1a01`):
  write, uint8: 0x01 = zero, 0x02 = reset
- **Session State** (`f7a30006-9c8e-4a4a-8e3a-7d3f8f5b1a01`):
  notify, uint8 enum: 0=idle, 1=calibrating, 2=sharpening, 3=paused

Standard services:
- **Battery Service:** 0x180F (Battery Level: 0x2A19, uint8 percentage)

UUIDs may change when firmware is finalized; keep them in
`gatt_constants.dart` so updates are localized.

## Design handoff

The `design/` folder contains the design system, prototype, and
documentation. Read these in order:
1. `design/README.md` — orientation
2. `design/translation-notes.md` — explicit guidance for native translation
3. `design/tokens.md` + `design/tokens.css` — design tokens
4. `design/components.md` + `design/ui.jsx` — component inventory
5. `design/screens.md` — per-screen specs and data requirements
6. `design/flow.md` — navigation graph

The prototype is React/Tailwind reference material, not code to translate
literally. Use it to understand visual intent and component contracts;
implement using idiomatic Flutter widgets.

## Working agreements

- **Always read referenced files before acting.** If `design/` or any
  referenced file is missing, stop and ask.
- **Stop when the turn's "definition of done" is met.** Don't expand scope
  unprompted.
- **Flag, don't fix, ambiguity.** If something is genuinely unclear or
  underspecified, ask before guessing.
- **Document deviations.** Anything you do that wasn't specified, surface
  it in your stop report.
- **No new dependencies without asking.** If you think a library is needed
  beyond what's listed, propose it; don't just add it.