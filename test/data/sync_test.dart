import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:quiz_arena/data/local/match_local_source.dart';
import 'package:quiz_arena/data/local/pending_score_local_source.dart';
import 'package:quiz_arena/data/sync/score_upload.dart';
import 'package:quiz_arena/data/sync/sync_coordinator.dart';
import 'package:quiz_arena/logic/leaderboard_boards.dart';
import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/match_record.dart';

import '../fakes/fake_cloud.dart';
import 'test_database.dart';

void main() {
  late Database db;
  late MatchLocalSource matches;
  late PendingScoreLocalSource queue;
  late FakeLeaderboardRepository cloud;
  late SyncCoordinator sync;
  String? uid;

  setUp(() async {
    db = await openTestDatabase();
    matches = MatchLocalSource(db);
    queue = PendingScoreLocalSource(db);
    cloud = FakeLeaderboardRepository();
    uid = 'u1';
    sync = SyncCoordinator(
      currentUid: () => uid,
      tasks: [
        uploadScores(
          queue,
          (owner, result) => cloud.submit(
            uid: owner,
            matchId: result.matchId,
            score: result.score,
            completedAt: result.completedAt,
          ),
        ),
      ],
    );
    await db.insert('players', {
      'id': 'p1',
      'firebase_uid': 'u1',
      'nickname': 'A',
      'created_at': 0,
    });
  });
  tearDown(() => db.close());

  Future<void> finish(String id, {int score = 100, GameMode? mode}) =>
      matches.saveFinishedMatch(
        MatchRecord(
          id: id,
          category: 'History',
          difficulty: 'Easy',
          mode: mode ?? GameMode.solo,
          completedAt: DateTime(2026, 12, 14),
          score: score,
          answers: const [],
        ),
        playerId: 'p1',
      );

  test('a result saved offline uploads once the phone is online', () async {
    cloud.online = false;
    await finish('m1');
    await sync.sync();

    final waiting = (await db.query('pending_scores')).single;
    expect(waiting['attempts'], 1);
    expect(waiting['last_error'], contains('No internet'));

    cloud.online = true;
    await sync.sync();
    await sync.sync();

    expect(cloud.submitted, ['m1']);
    expect(await db.query('pending_scores'), isEmpty);
  });

  test('a lost answer is retried and still counts once', () async {
    await finish('m1', score: 250);
    cloud.loseAnswer = true;
    await sync.sync();
    expect(await db.query('pending_scores'), hasLength(1));

    cloud.loseAnswer = false;
    await sync.sync();

    expect(cloud.submitted, ['m1', 'm1']);
    expect(cloud.best, {'u1': 250});
    expect(await db.query('pending_scores'), isEmpty);
  });

  test('two syncs at the same time send each result once', () async {
    await finish('m1');

    await Future.wait([sync.sync(), sync.sync()]);

    expect(cloud.submitted, ['m1']);
  });

  test('another account does not upload these results', () async {
    await finish('m1');
    uid = 'u2';

    await sync.sync();

    expect(cloud.submitted, isEmpty);
    expect(await db.query('pending_scores'), hasLength(1));
  });

  test('pass-and-play and pack games are not queued', () async {
    await finish('m1', mode: GameMode.passAndPlay);
    await finish('m2', mode: GameMode.pack);

    expect(await db.query('pending_scores'), isEmpty);
  });

  test('a week starts on Monday, UTC', () {
    expect(weeklyBoard(DateTime.utc(2026, 12, 14)), 'week-2026-12-14');
    expect(weeklyBoard(DateTime.utc(2026, 12, 20, 23, 59)), 'week-2026-12-14');
    expect(weeklyBoard(DateTime.utc(2027, 1, 1)), 'week-2026-12-28');
  });
}
