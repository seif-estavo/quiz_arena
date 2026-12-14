class TriviaCategory {
  const TriviaCategory({required this.id, required this.name});

  factory TriviaCategory.fromJson(Map<String, dynamic> json) =>
      TriviaCategory(id: json['id'] as int, name: json['name'] as String);

  /// The number Open Trivia DB expects in the `category` query parameter.
  final int id;
  final String name;
}
