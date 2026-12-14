import 'package:flutter/foundation.dart';

import '../data/repositories/trivia_repository.dart';
import '../models/trivia_category.dart';
import '../models/trivia_exception.dart';
import '../models/trivia_question.dart';

/// The categories of the game setup screen, and the questions of a new game.
class SetupViewModel extends ChangeNotifier {
  SetupViewModel(this._trivia);

  final TriviaRepository _trivia;

  List<TriviaCategory> _categories = const [];
  bool _isLoadingCategories = false;
  bool _isStarting = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<TriviaCategory> get categories => _categories;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isStarting => _isStarting;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories() async {
    _isLoadingCategories = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _categories = await _trivia.getCategories();
    } catch (error) {
      _errorMessage = _messageFor(error);
    }
    _isLoadingCategories = false;
    notifyListeners();
  }

  /// Loads [count] questions for each of [players]. Null when they could not
  /// be loaded.
  Future<List<TriviaQuestion>?> fetchQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
    int players = 1,
  }) async {
    if (_isStarting) return null;
    _isStarting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      // One request each, because the service returns at most 50.
      return [
        for (var player = 0; player < players; player++)
          ...await _trivia.getQuestions(
            categoryId: categoryId,
            difficulty: difficulty.toLowerCase(),
            count: count,
          ),
      ];
    } catch (error) {
      _errorMessage = _messageFor(error);
      return null;
    } finally {
      _isStarting = false;
      notifyListeners();
    }
  }

  String _messageFor(Object error) {
    if (error is TriviaException) return error.message;
    debugPrint('Loading trivia failed: $error');
    return TriviaError.unknown.message;
  }

  // The player can leave the screen while a request is still running.
  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
