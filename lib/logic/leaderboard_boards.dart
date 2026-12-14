/// The all-time leaderboard.
const globalBoard = 'global';

/// The weekly leaderboard [time] belongs to. A week starts on Monday 00:00
/// UTC, so every phone agrees on it whatever its time zone.
String weeklyBoard(DateTime time) {
  final utc = time.toUtc();
  final monday = DateTime.utc(utc.year, utc.month, utc.day - (utc.weekday - 1));
  return 'week-${monday.toIso8601String().substring(0, 10)}';
}
