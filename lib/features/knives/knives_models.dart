import 'package:freezed_annotation/freezed_annotation.dart';

part 'knives_models.freezed.dart';

/// Bevel geometry — locked to two values per `design/screens.md` § 06
/// (Add knife) bevel-type segmented control.
enum BevelType { single, double }

/// Photo treatment hint for [Knife.tone] — drives [KnifePhoto] rendering
/// (see `design/components.md`). `placeholder` is the tone-muted variant
/// shown for not-yet-shot frames.
enum KnifeTone { regular, placeholder }

/// Profile of a single knife in the collection.
///
/// Field shapes derive from data callouts in `design/screens.md` (Home,
/// Knives, Knife detail, Add knife). Dates are normalized to UTC at the
/// repository boundary.
@freezed
abstract class Knife with _$Knife {
  const factory Knife({
    required String id,
    required String name,

    /// Short descriptor under the title — e.g., "Petty 6\" · VG-10".
    /// Free text; nullable until the user sets type / steel / length.
    String? subLabel,

    /// Locked-but-soft category tag — chef, paring, petty, gyuto, etc.
    String? type,

    /// Physical blade length, inches. The 06-add-knife screen uses
    /// inches; conversion to cm happens at the display layer if the
    /// "Units" Settings preference is metric.
    double? lengthInches,

    /// Steel description as free text (e.g., "VG-10", "1095").
    String? steel,

    /// Target bevel angle in degrees. The Add-knife screen clamps 5–40;
    /// Pre-session clamps 8–30 — pick a canonical range during turn 2.
    required double targetAngle,
    @Default(BevelType.double) BevelType bevelType,

    /// Optional free-text note (e.g., "watch the kissaki near the tip").
    String? notes,

    /// Path / URI to the user's photo. Null falls back to the diagonal
    /// stripe placeholder.
    String? photoPath,

    /// Visual hint passed to [KnifePhoto]. `placeholder` swaps the
    /// surface to canvas for unconfirmed frames.
    @Default(KnifeTone.regular) KnifeTone tone,

    /// Most recent sharpening session timestamp. Null = never sharpened.
    DateTime? lastSharpenedAt,

    /// Cumulative stroke count across all sessions. Used for the
    /// "lifetime strokes" stat on Knife detail.
    @Default(0) int lifetimeStrokes,
    required DateTime createdAt,
  }) = _Knife;
}
