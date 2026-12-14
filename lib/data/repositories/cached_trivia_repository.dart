import '../../models/trivia_category.dart';
import '../../models/trivia_exception.dart';
import '../../models/trivia_question.dart';
import '../local/question_local_source.dart';
import 'trivia_repository.dart';

/// Asks the service first, saves what it gets, and uses the saved copy when
/// the service cannot be reached.
class CachedTriviaRepository implements TriviaRepository {
  CachedTriviaRepository({required this._api, required this._cache});

  final TriviaRepository _api;
  final QuestionLocalSource _cache;

  @override
  Future<List<TriviaCategory>> getCategories() async {
    try {
      await _cache.saveCategories(await _api.getCategories());
    } on TriviaException {
      final saved = await _cache.getCategories();
      if (saved.isEmpty) rethrow;
      return saved;
    }
    return _cache.getCategories();
  }

  @override
  Future<List<TriviaQuestion>> getQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
  }) async {
    try {
      final questions = await _api.getQuestions(
        categoryId: categoryId,
        difficulty: difficulty,
        count: count,
      );
      await _cache.saveQuestions(categoryId, questions);
      // They are about to be played, so offline play must not repeat them
      // before the others.
      await _cache.markUsed(categoryId, questions);
      return questions;
    } on TriviaException catch (error) {
      if (!error.canUseCache) rethrow;
      try {
        return await _cache.takeQuestions(
          categoryId: categoryId,
          difficulty: difficulty,
          count: count,
        );
      } on NotEnoughQuestions catch (shortage) {
        throw TriviaException(
          TriviaError.notEnoughSaved,
          '${error.message} Only ${shortage.available} unused saved questions '
          'match this choice.',
        );
      }
    }
  }
}
