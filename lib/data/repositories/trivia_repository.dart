import '../../models/trivia_category.dart';
import '../../models/trivia_question.dart';

/// What the app can ask for. The implementation decides whether the answer
/// comes from the API or from the SQLite cache.
abstract class TriviaRepository {
  Future<List<TriviaCategory>> getCategories();

  /// [difficulty] is `easy`, `medium` or `hard`.
  Future<List<TriviaQuestion>> getQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
  });
}
