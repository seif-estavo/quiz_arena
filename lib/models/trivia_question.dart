import 'dart:math';

class TriviaQuestion {
  TriviaQuestion({
    required this.text,
    required this.category,
    required this.difficulty,
    required List<String> options,
    required this.correctOption,
  }) : options = List.unmodifiable(options);

  /// Reads one Open Trivia DB result requested with `encode=url3986`.
  /// The text is decoded here and nowhere else.
  factory TriviaQuestion.fromJson(Map<String, dynamic> json, {Random? random}) {
    String decode(Object? value) => Uri.decodeComponent(value as String);

    final correctAnswer = decode(json['correct_answer']);
    final wrongAnswers = (json['incorrect_answers'] as List).map(decode);
    if (wrongAnswers.length != 3) {
      throw const FormatException('A question needs three wrong answers');
    }

    // The API sends the correct answer separately, so mix the four together
    // once. Screen rotation then cannot reorder them.
    final options = [correctAnswer, ...wrongAnswers]..shuffle(random);

    return TriviaQuestion(
      text: decode(json['question']),
      category: decode(json['category']),
      difficulty: decode(json['difficulty']),
      options: options,
      correctOption: options.indexOf(correctAnswer),
    );
  }

  final String text;
  final String category;
  final String difficulty;

  /// Always four answers, in the order they are shown.
  final List<String> options;

  /// Position of the correct answer in [options].
  final int correctOption;
}
