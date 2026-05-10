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
