import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/logic/challenge_outcome.dart';
import 'package:quiz_arena/logic/match_ids.dart';

void main() {
  ChallengeOutcome compare(int score, int seconds) => compareResults(
    yourScore: score,
    yourSeconds: seconds,
    friendScore: 500,
    friendSeconds: 40,
  );

  test('more points wins, then less time', () {
    expect(compare(600, 90), ChallengeOutcome.won);
    expect(compare(400, 1), ChallengeOutcome.lost);
    expect(compare(500, 39), ChallengeOutcome.won);
    expect(compare(500, 41), ChallengeOutcome.lost);
    expect(compare(500, 40), ChallengeOutcome.draw);
  });

  test('a match id leads back to its challenge', () {
    expect(challengeIdOf(challengeMatchId('abc', 'p1')), 'abc');
  });
}
