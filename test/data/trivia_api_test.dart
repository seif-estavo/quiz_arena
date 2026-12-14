import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/config/environment.dart';
import 'package:quiz_arena/data/api/trivia_api_source.dart';
import 'package:quiz_arena/models/trivia_exception.dart';
import 'package:quiz_arena/models/trivia_question.dart';

import '../fakes/fake_network.dart';

/// Answers token and category requests; [questions] answers the rest.
FakeNetwork _network(Object Function(RequestOptions request) questions) {
  var tokens = 0;
  return FakeNetwork((request) {
    if (request.path == 'api_token.php') return tokenReply('token-${++tokens}');
    if (request.path == 'api_category.php') return categoriesReply;
    return questions(request);
  });
}

Future<List<TriviaQuestion>> _ask(TriviaApiSource api) =>
    api.getQuestions(categoryId: 17, difficulty: 'easy', count: 1);

Matcher _failsWith(TriviaError error) =>
    throwsA(isA<TriviaException>().having((e) => e.error, 'error', error));

void main() {
  test('categories are read without a token or a pause', () async {
    final network = _network((_) => questionsReply(['unused']));

    final categories = await TriviaApiSource(network.dio()).getCategories();

    expect(categories.single.name, 'Science');
    expect(network.count('api_token.php'), 0);
    expect(network.pauses, isEmpty);
  });

  test('one token is requested and sent with every question request', () async {
    final network = _network((_) => questionsReply(['What is H2O?']));
    final api = TriviaApiSource(network.dio());

    final first = await _ask(api);
    await _ask(api);

    expect(first.single.text, 'What is H2O?');
    expect(network.count('api_token.php'), 1);
    final sent = network.requests.where((uri) => uri.path.endsWith('api.php'));
    expect(sent.map((uri) => uri.queryParameters['token']), [
      'token-1',
      'token-1',
    ]);
    expect(sent.first.queryParameters['encode'], 'url3986');
    expect(sent.first.queryParameters['type'], 'multiple');
  });

  test('question requests are kept 5 seconds apart', () async {
    final network = _network((_) => questionsReply(['Q']));
    final api = TriviaApiSource(network.dio());

    await Future.wait([_ask(api), _ask(api), _ask(api)]);

    // The third one left 10.4 seconds after the first.
    expect(network.elapsed, const Duration(milliseconds: 10400));
  });

  for (final code in [3, 4]) {
    test('a new token is requested after response code $code', () async {
      final network = _network(
        (request) => request.queryParameters['token'] == 'token-1'
            ? {'response_code': code, 'results': <Object>[]}
            : questionsReply(['Fresh']),
      );

      final questions = await _ask(TriviaApiSource(network.dio()));

      expect(questions.single.text, 'Fresh');
      expect(network.count('api_token.php'), 2);
      expect(network.count('api.php'), 2);
    });
  }

  test('the token is renewed only once per request', () async {
    final network = _network(
      (_) => {'response_code': 4, 'results': <Object>[]},
    );

    await expectLater(
      _ask(TriviaApiSource(network.dio())),
      _failsWith(TriviaError.session),
    );
    expect(network.count('api.php'), 2);
  });

  test('a timeout is retried after a growing pause', () async {
    var calls = 0;
    final network = _network(
      (_) => ++calls < 3
          ? DioExceptionType.receiveTimeout
          : questionsReply(['Third time']),
    );

    final questions = await _ask(TriviaApiSource(network.dio()));

    expect(questions.single.text, 'Third time');
    expect(network.pauses, contains(const Duration(seconds: 1)));
    expect(network.pauses, contains(const Duration(seconds: 2)));
  });

  for (final failure in [
    (answer: 500, error: TriviaError.server),
    (answer: 429, error: TriviaError.tooManyRequests),
    (
      answer: {'response_code': 5, 'results': <Object>[]},
      error: TriviaError.tooManyRequests,
    ),
  ]) {
    test(
      'gives up after 3 tries when the answer is ${failure.answer}',
      () async {
        final network = _network((_) => failure.answer);

        await expectLater(
          _ask(TriviaApiSource(network.dio())),
          _failsWith(failure.error),
        );
        expect(network.count('api.php'), 3);
      },
    );
  }

  test('being offline fails at once, without retries', () async {
    final network = _network((_) => DioExceptionType.connectionError);

    await expectLater(
      _ask(TriviaApiSource(network.dio())),
      _failsWith(TriviaError.noConnection),
    );
    expect(network.count('api.php'), 1);
  });

  test('too few questions gives a clear message', () async {
    final network = _network(
      (_) => {'response_code': 1, 'results': <Object>[]},
    );

    await expectLater(
      _ask(TriviaApiSource(network.dio())),
      _failsWith(TriviaError.noResults),
    );
  });

  test('development logs requests with the token hidden', () async {
    // The repeated request already carries the token when it is logged.
    var calls = 0;
    final network = _network((_) => ++calls == 1 ? 500 : questionsReply(['Q']));

    await _ask(TriviaApiSource(network.dio()));

    final log = network.logs.join('\n');
    expect(log, contains('API request: GET'));
    expect(log, contains('token=hidden'));
    expect(log, isNot(contains('token-1')));
  });

  test('production does not log', () async {
    final network = _network((_) => questionsReply(['Q']));

    await _ask(TriviaApiSource(network.dio(Environment.named('prod'))));

    expect(network.logs, isEmpty);
  });
}
