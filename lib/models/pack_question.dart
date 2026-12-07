class PackQuestion {
  PackQuestion({
    required this.text,
    required List<String> options,
    required this.correctOption,
  }) : options = List.unmodifiable(options);

  final String text;
  final List<String> options;
  final int correctOption;
}
