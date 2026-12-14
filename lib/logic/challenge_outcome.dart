enum ChallengeOutcome { won, lost, draw }

/// More points wins. With equal points, the faster player wins.
ChallengeOutcome compareResults({
  required int yourScore,
  required int yourSeconds,
  required int friendScore,
  required int friendSeconds,
}) {
  if (yourScore != friendScore) {
    return yourScore > friendScore
        ? ChallengeOutcome.won
        : ChallengeOutcome.lost;
  }
  if (yourSeconds == friendSeconds) return ChallengeOutcome.draw;
  return yourSeconds < friendSeconds
      ? ChallengeOutcome.won
      : ChallengeOutcome.lost;
}
