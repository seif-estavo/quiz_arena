import 'package:quiz_arena/data/repositories/trivia_repository.dart';
import 'package:quiz_arena/models/trivia_category.dart';
import 'package:quiz_arena/models/trivia_exception.dart';
import 'package:quiz_arena/models/trivia_question.dart';

class FakeTriviaRepository implements TriviaRepository {
  /// When set, every request fails with it.
  TriviaException? failure;

  @override
  Future<List<TriviaCategory>> getCategories() async {
    if (failure != null) throw failure!;
    return const [TriviaCategory(id: 17, name: 'Science')];
  }

  @override
  Future<List<TriviaQuestion>> getQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
  }) async {
    if (failure != null) throw failure!;
    return [
      TriviaQuestion(
        text: 'Which planet is red?',
        category: 'Science',
        difficulty: difficulty,
        options: const ['Mars', 'Venus', 'Earth', 'Jupiter'],
        correctOption: 0,
      ),
    ];
  }
}

/// Questions with the answer "Mars" first, for tests that play a game.
List<TriviaQuestion> sampleQuestions([int count = 1]) => [
  for (var number = 1; number <= count; number++)
    TriviaQuestion(
      text: 'Question number $number?',
      category: 'Science',
      difficulty: 'easy',
      options: const ['Mars', 'Venus', 'Earth', 'Jupiter'],
      correctOption: 0,
    ),
];
