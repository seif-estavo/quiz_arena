import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:quiz_arena/data/api/trivia_api_source.dart';
import 'package:quiz_arena/data/local/question_local_source.dart';
import 'package:quiz_arena/data/repositories/cached_trivia_repository.dart';
import 'package:quiz_arena/models/trivia_exception.dart';

import '../fakes/fake_network.dart';
import 'test_database.dart';

void main() {
  late Database db;
  late FakeNetwork network;
  late CachedTriviaRepository trivia;
  var online = true;
  var texts = ['One', 'Two'];

  setUp(() async {
    online = true;
    texts = ['One', 'Two'];
    db = await openTestDatabase();
    network = FakeNetwork((request) {
      if (!online) return DioExceptionType.connectionError;
      if (request.path == 'api_token.php') return tokenReply('t');
      if (request.path == 'api_category.php') return categoriesReply;
      return questionsReply(texts);
    });
    trivia = CachedTriviaRepository(
      api: TriviaApiSource(network.dio()),
      cache: QuestionLocalSource(db),
    );
  });
  tearDown(() => db.close());

  Future<List<String>> play(int count) async {
    final questions = await trivia.getQuestions(
      categoryId: 17,
      difficulty: 'easy',
      count: count,
    );
    return [for (final question in questions) question.text];
  }

  test('categories stay available offline', () async {
    await trivia.getCategories();
    online = false;

    expect((await trivia.getCategories()).single.name, 'Science');
  });

  test('offline with nothing saved explains the failure', () async {
    online = false;

    await expectLater(trivia.getCategories(), throwsA(isA<TriviaException>()));
  });

  test('offline play uses questions that were not played before', () async {
    await trivia.getCategories();
    await play(2);
    // A question saved earlier and never played.
    await db.insert('cached_questions', {
      'category_id': 17,
      'difficulty': 'easy',
      'question_text': 'Unplayed',
      'options': '["a","b","c","d"]',
      'correct_option': 0,
    });
    online = false;

    expect(await play(1), ['Unplayed']);
  });

  test('offline says how many saved questions there are', () async {
    await trivia.getCategories();
    await play(2);
    online = false;

    await expectLater(
      play(5),
      throwsA(
        isA<TriviaException>().having(
          (e) => e.error,
          'error',
          TriviaError.notEnoughSaved,
        ),
      ),
    );
  });
}
