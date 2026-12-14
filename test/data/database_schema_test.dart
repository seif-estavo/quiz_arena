import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/database_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // A real SQLite database in memory on this computer, without encryption.
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onConfigure: DatabaseSchema.configure,
        onCreate: DatabaseSchema.create,
      ),
    );
  });

  tearDown(() => db.close());

  Future<void> insertMatch() async {
    await db.insert('players', {'id': 'p1', 'nickname': 'A', 'created_at': 0});
    await db.insert('matches', {
      'id': 'm1',
      'player_id': 'p1',
      'mode': 'solo',
      'category': 'History',
      'difficulty': 'easy',
      'score': 100,
      'completed_at': 0,
    });
  }

  test('creates the eight required tables', () async {
    final rows = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: "type = 'table' AND name NOT LIKE 'sqlite_%'",
    );

    expect(
      rows.map((row) => row['name']),
      unorderedEquals([
        'players',
        'categories',
        'cached_questions',
        'question_packs',
        'pack_questions',
        'matches',
        'match_answers',
        'pending_scores',
      ]),
    );
  });

  test('a score cannot be queued for a match that was not saved', () async {
    await expectLater(
      db.insert('pending_scores', {'match_id': 'missing'}),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('the same match cannot be queued twice', () async {
    await insertMatch();
    await db.insert('pending_scores', {'match_id': 'm1'});

    await expectLater(
      db.insert('pending_scores', {'match_id': 'm1'}),
      throwsA(isA<DatabaseException>()),
    );
  });
}
