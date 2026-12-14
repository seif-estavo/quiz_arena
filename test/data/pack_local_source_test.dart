import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:quiz_arena/data/local/database_schema.dart';
import 'package:quiz_arena/data/local/pack_local_source.dart';
import 'package:quiz_arena/models/pack_question.dart';
import 'package:quiz_arena/models/question_pack.dart';

import 'test_database.dart';

QuestionPack _pack({bool shared = false, String title = 'Capitals'}) =>
    QuestionPack(
      id: 'k1',
      title: title,
      authorNickname: 'Yousif',
      questionCount: 1,
      isOwned: true,
      isShared: shared,
      questions: [
        PackQuestion(
          text: 'Capital of Egypt?',
          options: const ['Cairo', 'Giza', 'Luxor', 'Aswan'],
          correctOption: 0,
        ),
      ],
    );

void main() {
  late Database db;
  late PackLocalSource packs;

  setUp(() async {
    db = await openTestDatabase();
    packs = PackLocalSource(db);
    await db.insert('players', {
      'id': 'p1',
      'firebase_uid': 'u1',
      'nickname': 'Yousif',
      'created_at': 0,
    });
  });
  tearDown(() => db.close());

  test('a saved pack comes back with its questions', () async {
    await packs.save(_pack(), ownerId: 'p1');

    final saved = (await packs.packsFor('p1')).single;

    expect(saved.isOwned, isTrue);
    expect(saved.questions.single.options.first, 'Cairo');
    expect(await packs.pendingFor('u1'), isEmpty, reason: 'private');
  });

  test('editing replaces the questions', () async {
    await packs.save(_pack(), ownerId: 'p1');
    await packs.save(_pack(title: 'New title'), ownerId: 'p1');

    expect((await packs.packsFor('p1')).single.title, 'New title');
    expect(await db.query('pack_questions'), hasLength(1));
  });

  test('a shared pack waits for upload until confirmed', () async {
    await packs.save(_pack(shared: true), ownerId: 'p1');
    final pending = (await packs.pendingFor('u1')).single;

    // An old confirmation must not clear a newer change.
    await packs.markUploaded('k1', pending.updatedAt - 1);
    expect(await packs.pendingFor('u1'), hasLength(1));

    await packs.markUploaded('k1', pending.updatedAt);
    expect(await packs.pendingFor('u1'), isEmpty);
  });

  test('making a pack private is uploaded too', () async {
    await packs.save(_pack(shared: true), ownerId: 'p1');
    await packs.markUploaded(
      'k1',
      (await packs.pendingFor('u1')).single.updatedAt,
    );

    await packs.save(_pack(), ownerId: 'p1');

    expect((await packs.pendingFor('u1')).single.pack.isShared, isFalse);
  });

  test('a downloaded pack is not owned', () async {
    await packs.save(_pack(shared: true));

    expect((await packs.packsFor('p1')).single.isOwned, isFalse);
  });

  test('upgrading from version 1 adds the upload mark', () async {
    final old = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await old.execute('CREATE TABLE question_packs(id TEXT PRIMARY KEY)');
    await old.insert('question_packs', {'id': 'k1'});

    await DatabaseSchema.upgrade(old, 1, 2);

    expect((await old.query('question_packs')).single['needs_upload'], 0);
    await old.close();
  });

  test('a malformed shared question is refused', () {
    expect(
      () => PackQuestion.fromJson({
        'text': 'Q',
        'options': ['a', 'b'],
        'correct': 0,
      }),
      throwsFormatException,
    );
  });
}
