import 'pack_question.dart';

class QuestionPack {
  QuestionPack({
    required this.id,
    required this.title,
    required this.authorNickname,
    required this.questionCount,
    required this.isOwned,
    required this.isShared,
    List<PackQuestion> questions = const [],
  }) : questions = List.unmodifiable(questions);

  final String id;
  final String title;
  final String authorNickname;
  final int questionCount;
  final bool isOwned;
  final bool isShared;
  // A summary can be shown before its full question set has been loaded.
  final List<PackQuestion> questions;
}
