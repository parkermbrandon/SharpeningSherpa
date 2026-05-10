import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_models.freezed.dart';

/// Per-grit summary of a single session — see `design/screens.md` § 10
/// (Summary) "By grit" list.
@freezed
abstract class GritBreakdown with _$GritBreakdown {
  const factory GritBreakdown({
    /// Display label (e.g., "#1000").
    required String label,
    required int strokes,

    /// Fraction of strokes inside the tolerance band, 0–1.
    required double inBandFraction,
  }) = _GritBreakdown;
}

/// A completed sharpening session — the unit stored by
/// [SessionRepository] and rendered on Summary / History.
///
/// Sessions are append-only from the user's perspective (Settings doesn't
/// let you delete one); turn-2's drift schema may add a soft-delete flag.
@freezed
abstract class Session with _$Session {
  const factory Session({
    required String id,
    required String knifeId,

    /// Denormalized for listings (Home, History, Knife detail) so we
    /// don't fan out joins in the live UI.
    required String knifeName,
    required DateTime startedAt,
    required Duration duration,
    required int strokes,

    /// Fraction of session time inside the tolerance band, 0–1. Drives
    /// the big "% in band" readout on Summary.
    required double inBandFraction,

    /// Average absolute deviation from target angle, degrees.
    required double avgDeviationDeg,

    /// Largest single-sample deviation, degrees.
    required double maxDeviationDeg,

    /// Computed at write time against this knife's prior sessions —
    /// see `design/translation-notes.md` § Personal best.
    @Default(false) bool isPersonalBest,
    required double targetAngleDeg,
    required double toleranceDeg,

    /// Sampled bevel-vs-time series — order ~100 samples per the Summary
    /// spec. Empty for sessions older than the introduction of sampling.
    @Default(<double>[]) List<double> bevelSeries,

    /// Per-grit breakdown for the Summary "By grit" card. Null for
    /// pre-grit-tracking sessions.
    List<GritBreakdown>? gritBreakdown,

    /// Optional user-authored note from the Summary "Add note" affordance.
    String? note,
  }) = _Session;
}
