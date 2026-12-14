import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/models/trivia_category.dart';
import 'package:quiz_arena/models/trivia_question.dart';

void main() {
  // A real response saved from the API, so the test needs no internet.
  final response = jsonDecode(
    File('test/fixtures/questions_url3986.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final results = (response['results'] as List).cast<Map<String, dynamic>>();

  test('decodes the question, category and answers', () {
    final question = TriviaQuestion.fromJson(results.first);

    expect(
      question.text,
      'How many degrees Fahrenheit is 100 degrees Celsius? ',
    );
    expect(question.category, 'Science & Nature');
    expect(question.options, unorderedEquals(['212', '326', '100', '451']));
  });

  test('correctOption still points at the right answer after shuffling', () {
    for (var seed = 0; seed < 20; seed++) {
      final question = TriviaQuestion.fromJson(
        results.first,
        random: Random(seed),
      );

      expect(question.options[question.correctOption], '212');
    }
  });

  test('rejects a question without exactly three wrong answers', () {
    final broken = {
      ...results.first,
      'incorrect_answers': ['326'],
    };

    expect(() => TriviaQuestion.fromJson(broken), throwsFormatException);
  });

  test('reads a category', () {
    final category = TriviaCategory.fromJson({
      'id': 9,
      'name': 'General Knowledge',
    });

    expect(category.id, 9);
    expect(category.name, 'General Knowledge');
  });
}
