import 'streak.dart';

const dailyReminderHour = 10;
const streakWarningHour = 20;

/// The next time the clock shows [hour], starting today.
DateTime nextAt(DateTime now, int hour) {
  final today = DateTime(now.year, now.month, now.day, hour);
  return now.isBefore(today)
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour);
}

/// When to warn that a streak is about to end, or null when there is nothing
/// to lose. After playing today, the risk moves to tomorrow evening.
DateTime? streakWarningTime(DateTime now, Iterable<DateTime> games) {
  if (currentStreak(games, now) == 0) return null;
  final playedToday = games.any(
    (game) =>
        game.year == now.year && game.month == now.month && game.day == now.day,
  );
  if (playedToday) {
    return DateTime(now.year, now.month, now.day + 1, streakWarningHour);
  }
  final tonight = DateTime(now.year, now.month, now.day, streakWarningHour);
  return now.isBefore(tonight) ? tonight : null;
}
