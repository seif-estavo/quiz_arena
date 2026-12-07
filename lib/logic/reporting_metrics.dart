import '../models/match_record.dart';

class ReportingMetrics {
  static double overallAccuracyPercent(List<MatchRecord> matches) {
    var correctCount = 0;
    var questionCount = 0;

    for (final match in matches) {
      correctCount += match.correctCount;
      questionCount += match.answers.length;
    }

    return questionCount == 0 ? 0 : correctCount / questionCount * 100;
  }
}
