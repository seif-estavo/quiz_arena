/// Ids for games that may be finished only once. Saving a second result under
/// the same id does nothing, so only the first completed attempt counts.
String dailyMatchId(DateTime day, String playerId) =>
    'daily|${day.year}-${day.month}-${day.day}|$playerId';

String challengeMatchId(String challengeId, String playerId) =>
    'challenge|$challengeId|$playerId';

String challengeIdOf(String matchId) => matchId.split('|')[1];
