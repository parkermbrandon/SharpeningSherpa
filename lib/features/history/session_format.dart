/// Date and duration formatters shared across Home, Knife detail, History,
/// and Summary session-row renderers. Pure functions — no provider, no
/// async, no formatting locale (Sharpening Sherpa is en-US only this
/// release).
library;

/// Relative-day phrase: "Today", "Yesterday", "N days ago", "N weeks ago".
/// Compares `when` (UTC) against `now ?? DateTime.now().toUtc()`. Returns a
/// stable bucket suitable for session-row meta lines.
String relative(DateTime when, {DateTime? now}) {
  final reference = (now ?? DateTime.now().toUtc());
  final diff = reference.difference(when);
  if (diff.inDays == 0) return 'Today';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  final weeks = (diff.inDays / 7).floor();
  return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
}

/// Duration formatter: `Nm SSs`, e.g. "11m 42s". Always two-digit seconds.
String formatDur(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '${m}m ${s.toString().padLeft(2, '0')}s';
}
