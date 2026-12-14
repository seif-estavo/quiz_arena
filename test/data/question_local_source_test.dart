import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/question_local_source.dart';
import 'package:quiz_arena/models/trivia_category.dart';
import 'package:quiz_arena/models/trivia_question.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_database.dart';

void main() {
  late Database db;
  late QuestionLocalSource cache;

  setUp(() async {
    db = await openTestDatabase();
    cache = QuestionLocalSource(db);
    await cache.saveCategories(const [TriviaCategory(id: 9, name: 'General')]);
  });

  tearDown(() => db.close());

  Future<void> save(String difficulty, int count) => cache.saveQuestions(9, [
    for (var i = 0; i < count; i++)
      TriviaQuestion(
        text: '$difficulty $i',
        category: 'General',
        difficulty: difficulty,
        options: const ['a', 'b', 'c', 'd'],
        correctOption: 0,
      ),
  ]);

  Future<List<String>> take(String difficulty, int count) async {
    final questions = await cache.takeQuestions(
      categoryId: 9,
      difficulty: difficulty,
      count: count,
    );
    return [for (final question in questions) question.text];
  }

  test('nothing repeats until every question has been used', () async {
    await save('easy', 10);

    final first = await take('easy', 5);
    final second = await take('easy', 5);

    expect({...first, ...second}, hasLength(10));
    expect(await take('easy', 5), hasLength(5));
  });

  test('leftovers are used before the next cycle starts', () async {
    await save('easy', 8);

    final first = await take('easy', 5);
    final second = await take('easy', 5);

    expect({...first, ...second}, hasLength(8));
    expect(second.toSet(), hasLength(5));
  });

  test('no new cycle while another difficulty is unused', () async {
    await save('easy', 5);
    await save('medium', 5);
    await take('easy', 5);

    await expectLater(take('easy', 5), throwsA(isA<NotEnoughQuestions>()));

    await take('medium', 5);
    expect(await take('easy', 5), hasLength(5));
  });

  test('downloading a question again keeps it used', () async {
    await save('easy', 5);
    await save('medium', 5);
    await take('easy', 5);

    await save('easy', 5);

    await expectLater(take('easy', 5), throwsA(isA<NotEnoughQuestions>()));
  });
}
