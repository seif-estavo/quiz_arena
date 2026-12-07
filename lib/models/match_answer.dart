class MatchAnswer {
  const MatchAnswer({
    required this.question,
    required this.chosenAnswer,
    required this.correctAnswer,
    required this.timeTakenSeconds,
  });

  final String question;
  final String? chosenAnswer;
  final String correctAnswer;
  final int timeTakenSeconds;

  bool get isCorrect => chosenAnswer == correctAnswer;
}
