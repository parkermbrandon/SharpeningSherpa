/// Named constants for the live Sharpen view.
///
/// Pulled out of `sharpen_screen.dart` so the [SsArcDial] / [SsGlanceBar]
/// components can reach them without taking a dependency on the screen
/// file. Values track `design/translation-notes.md` § "The live
/// sharpening view (09)".
library;

/// Half-width of the in-band tolerance window, degrees.
///
/// TODO: wire to GATT Tolerance Band (0xf7a30004) when firmware lands.
/// Until then this is a single hardcoded constant — same placeholder
/// pattern as `_minutesPerGrit` in pre_session_screen.dart.
const double kToleranceDeg = 1.0;

/// One-pole EMA smoothing factor for the displayed angle.
/// `s = alpha * raw + (1 - alpha) * s_prev`. 0.3 per translation-notes § 09.
const double kEmaAlpha = 0.3;

/// Treat the connection as lost if no fresh angle sample arrives within
/// this gap. Catches silent stream stalls that don't surface as a BLE
/// disconnect event.
const Duration kLostConnSampleGap = Duration(seconds: 2);

/// Minimum spacing between band-crossing haptic pulses. Prevents a wobble
/// at the band boundary from rattling the user's hand.
const Duration kHapticDebounce = Duration(milliseconds: 500);

/// Color-transition duration on band changes — dial needle, status text.
/// Fast enough to feel responsive, slow enough not to strobe at the
/// boundary. Slightly longer than the glance bar's 90 ms because the
/// dial-color change carries more visual weight and benefits from a
/// touch of damping.
const int kBandTransitionMs = 120;

/// Glance-bar `AnimatedContainer` duration for background + height
/// transitions. Matches `09-sharpen.html`'s
/// `transition: background 90ms linear, height 90ms linear`.
const int kBarTransitionMs = 90;
