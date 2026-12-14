import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/match_local_source.dart';
import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/match_answer.dart';
import 'package:quiz_arena/models/match_record.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_database.dart';

void main() {
  late Database db;
  late MatchLocalSource matches;

  setUp(() async {
    db = await openTestDatabase();
    matches = MatchLocalSource(db);
    await db.insert('players', {'id': 'p1', 'nickname': 'A', 'created_at': 0});
  });

  tearDown(() => db.close());

  MatchRecord match(String id, {int day = 1}) => MatchRecord(
    id: id,
    category: 'History',
    difficulty: 'easy',
    mode: GameMode.solo,
    completedAt: DateTime(2026, 12, day),
    score: 100,
    answers: const [
      MatchAnswer(
        question: 'First?',
        chosenAnswer: 'Yes',
        correctAnswer: 'Yes',
        timeTakenSeconds: 3,
      ),
      MatchAnswer(
        question: 'Second?',
        chosenAnswer: null,
        correctAnswer: 'No',
        timeTakenSeconds: 30,
      ),
    ],
  );

  test('saving a match also queues its score', () async {
    await matches.saveFinishedMatch(match('m1'), playerId: 'p1');

    expect(await db.query('match_answers'), hasLength(2));
    expect(await db.query('pending_scores'), hasLength(1));
  });

  test('saving the same match twice counts it once', () async {
    await matches.saveFinishedMatch(match('m1'), playerId: 'p1');
    // As if the score had already been uploaded and left the queue.
    await db.delete('pending_scores');
    await matches.saveFinishedMatch(match('m1'), playerId: 'p1');

    expect(await db.query('matches'), hasLength(1));
    expect(await db.query('pending_scores'), isEmpty);
  });

  test('nothing is saved if queueing the score fails', () async {
    await db.execute('''
      CREATE TRIGGER fail_queue BEFORE INSERT ON pending_scores
      BEGIN SELECT RAISE(ABORT, 'forced failure'); END''');

    await expectLater(
      matches.saveFinishedMatch(match('m1'), playerId: 'p1'),
      throwsA(isA<DatabaseException>()),
    );
    expect(await db.query('matches'), isEmpty);
    expect(await db.query('match_answers'), isEmpty);
  });

  test('history is newest first and keeps every answer', () async {
    await matches.saveFinishedMatch(match('old', day: 1), playerId: 'p1');
    await matches.saveFinishedMatch(match('new', day: 2), playerId: 'p1');

    final history = await matches.getHistory('p1');

    expect(history.map((record) => record.id), ['new', 'old']);
    expect(history.first.answers.map((answer) => answer.question), [
      'First?',
      'Second?',
    ]);
    expect(history.first.answers.last.chosenAnswer, isNull);
    expect(history.first.correctCount, 1);
  });
}
