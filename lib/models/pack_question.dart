class PackQuestion {
  PackQuestion({
    required this.text,
    required List<String> options,
    required this.correctOption,
  }) : options = List.unmodifiable(options);

  /// Reads a question saved in the cloud, refusing a malformed one.
  factory PackQuestion.fromJson(Map<String, dynamic> json) {
    final options = List<String>.from(json['options'] as List);
    final correct = json['correct'] as int;
    if (options.length != 4 || correct < 0 || correct > 3) {
      throw const FormatException('A question needs four options');
    }
    return PackQuestion(
      text: json['text'] as String,
      options: options,
      correctOption: correct,
    );
  }

  final String text;
  final List<String> options;
  final int correctOption;

  Map<String, Object> toJson() => {
    'text': text,
    'options': options,
    'correct': correctOption,
  };
}
