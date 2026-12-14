/// Days in a row with at least one finished game, counted in the phone's time
/// zone. The streak is still alive if the last game was yesterday.
int currentStreak(Iterable<DateTime> games, DateTime now) {
  DateTime day(DateTime time) => DateTime(time.year, time.month, time.day);
  // Built from the date parts, so a clock change cannot skip a day.
  DateTime before(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);

  final played = {for (final game in games) day(game)};
  var date = day(now);
  if (!played.contains(date)) date = before(date);

  var streak = 0;
  while (played.contains(date)) {
    streak++;
    date = before(date);
  }
  return streak;
}
