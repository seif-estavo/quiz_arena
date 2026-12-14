import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:quiz_arena/config/environment.dart';
import 'package:quiz_arena/data/api/trivia_dio.dart';

/// Stands in for the network: [reply] answers each request.
class FakeNetwork implements HttpClientAdapter {
  FakeNetwork(this.reply);

  Object Function(RequestOptions request) reply;

  /// Every address that was asked for, in order.
  final requests = <Uri>[];

  /// Every pause the app asked for. The fake clock jumps instead of waiting.
  final pauses = <Duration>[];
  DateTime _clock = DateTime(2026);

  /// How far the fake clock has moved.
  Duration get elapsed => _clock.difference(DateTime(2026));

  final logs = <String>[];

  Dio dio([Environment environment = Environment.dev]) => createTriviaDio(
    environment,
    adapter: this,
    now: () => _clock,
    wait: (pause) async {
      pauses.add(pause);
      _clock = _clock.add(pause);
    },
    log: logs.add,
  );

  int count(String path) =>
      requests.where((uri) => uri.path.endsWith(path)).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    final answer = reply(options);
    if (answer is DioExceptionType) {
      throw DioException(requestOptions: options, type: answer);
    }
    final (status, body) = answer is int
        ? (answer, <String, Object>{})
        : (200, answer);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object> tokenReply(String token) => {
  'response_code': 0,
  'token': token,
};

Map<String, Object> questionsReply(List<String> texts) => {
  'response_code': 0,
  'results': [
    for (final text in texts)
      {
        'type': 'multiple',
        'difficulty': 'easy',
        'category': 'Science',
        'question': Uri.encodeComponent(text),
        'correct_answer': 'Right',
        'incorrect_answers': ['Wrong%201', 'Wrong%202', 'Wrong%203'],
      },
  ],
};

const categoriesReply = {
  'trivia_categories': [
    {'id': 17, 'name': 'Science'},
  ],
};
