import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/logic/challenge_events.dart';
import 'package:quiz_arena/logic/reminders.dart';
import 'package:quiz_arena/models/friend_challenge.dart';

FriendChallenge _challenge({bool received = true, int? yours, int? theirs}) =>
    FriendChallenge(
      id: 'c1',
      friendNickname: 'Seif',
      category: 'Science',
      difficulty: 'Easy',
      questionCount: 5,
      isReceived: received,
      status: yours != null && theirs != null
          ? ChallengeStatus.completed
          : ChallengeStatus.pending,
      yourScore: yours,
      friendScore: theirs,
    );

void main() {
  test('a reminder goes to the next time the clock shows the hour', () {
    expect(nextAt(DateTime(2026, 12, 14, 9), 10), DateTime(2026, 12, 14, 10));
    expect(nextAt(DateTime(2026, 12, 14, 10), 10), DateTime(2026, 12, 15, 10));
  });

  test('the streak warning follows the last game', () {
    final noon = DateTime(2026, 12, 14, 12);

    expect(streakWarningTime(noon, []), isNull);
    // Played yesterday only: warn tonight.
    expect(
      streakWarningTime(noon, [DateTime(2026, 12, 13)]),
      DateTime(2026, 12, 14, 20),
    );
    // Already played today: warn tomorrow night.
    expect(
      streakWarningTime(noon, [DateTime(2026, 12, 14, 8)]),
      DateTime(2026, 12, 15, 20),
    );
    // Too late for tonight.
    expect(
      streakWarningTime(DateTime(2026, 12, 14, 21), [DateTime(2026, 12, 13)]),
      isNull,
    );
  });

  test('a new challenge and its result are each announced once', () {
    final shown = <String>{};
    List<String> announce(FriendChallenge challenge) {
      final events = newChallengeEvents([challenge], shown);
      shown.addAll(events.map((event) => event.key));
      return [for (final event in events) event.key];
    }

    expect(announce(_challenge()), ['received:c1']);
    expect(announce(_challenge()), isEmpty);
    expect(announce(_challenge(yours: 1, theirs: 2)), ['result:c1']);
    expect(announce(_challenge(yours: 1, theirs: 2)), isEmpty);
  });

  test('a challenge you sent is not announced to you', () {
    expect(newChallengeEvents([_challenge(received: false)], {}), isEmpty);
  });
}
