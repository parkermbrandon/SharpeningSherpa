import 'history_models.dart';

/// A grouped bucket of sessions for the History screen.
class SessionBucket {
  const SessionBucket({required this.heading, required this.sessions});
  final String heading;
  final List<Session> sessions;
}

/// Bucket [sessions] (newest first, as the repository emits them) into
/// readable date headings. Buckets:
/// - "This week" — sessions in the current week (Mon-anchored)
/// - "Last week" — sessions in the previous week
/// - "{Month name}" — older sessions, this calendar year
/// - "{Month name} {year}" — older sessions, prior years
///
/// Empty buckets are dropped from the result.
List<SessionBucket> groupSessionsByPeriod(
  List<Session> sessions, {
  DateTime? now,
}) {
  if (sessions.isEmpty) return const [];
  final reference = (now ?? DateTime.now().toUtc());
  final today = DateTime.utc(reference.year, reference.month, reference.day);

  // Monday-anchored start of the current week.
  final daysSinceMonday = today.weekday - DateTime.monday;
  final thisWeekStart = today.subtract(Duration(days: daysSinceMonday));
  final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));

  final buckets = <String, List<Session>>{};
  final order = <String>[];

  void put(String heading, Session s) {
    if (!buckets.containsKey(heading)) {
      buckets[heading] = [];
      order.add(heading);
    }
    buckets[heading]!.add(s);
  }

  for (final s in sessions) {
    final day = DateTime.utc(
        s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (!day.isBefore(thisWeekStart)) {
      put('This week', s);
    } else if (!day.isBefore(lastWeekStart)) {
      put('Last week', s);
    } else if (day.year == reference.year) {
      put(_monthName(day.month), s);
    } else {
      put('${_monthName(day.month)} ${day.year}', s);
    }
  }

  return [for (final h in order) SessionBucket(heading: h, sessions: buckets[h]!)];
}

String _monthName(int m) => const [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ][m - 1];
