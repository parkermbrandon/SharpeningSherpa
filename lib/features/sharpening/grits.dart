/// Sharpening grits available to a Pre-session run.
///
/// Hardcoded for this turn. Per-knife default-grit selection is a future
/// enhancement (no `Knife.preferredGrits` field today). Order matters:
/// the list reads coarse → fine, matching the position bar shown in the
/// Pre-session checklist.
class Grit {
  const Grit({
    required this.id,
    required this.label,
    required this.sub,
    required this.position,
  });

  final String id;
  final String label;
  final String sub;

  /// 0–1 position on the coarse-to-fine scale, drives the row's
  /// position-on-the-scale bar.
  final double position;
}

/// Source of truth for the four-grit ladder. Locked educational copy on
/// `sub` per `design/screens.md` § 07.
const List<Grit> kGrits = [
  Grit(id: '400',  label: '#400',  sub: 'Repair edge', position: 0.10),
  Grit(id: '1000', label: '#1000', sub: 'Set bevel',   position: 0.40),
  Grit(id: '3000', label: '#3000', sub: 'Refine',      position: 0.70),
  Grit(id: '8000', label: '#8000', sub: 'Polish',      position: 0.95),
];
