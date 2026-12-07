import 'package:flutter/material.dart';

import '../../models/match_answer.dart';

class AnswerReviewTile extends StatelessWidget {
  const AnswerReviewTile({super.key, required this.answer});

  final MatchAnswer answer;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(answer.question),
        subtitle: Text(
          'Your answer: ${answer.chosenAnswer ?? 'Not answered'}\n'
          'Correct answer: ${answer.correctAnswer}\n'
          'Time taken: ${answer.timeTakenSeconds} s',
        ),
        trailing: Icon(
          answer.isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
          semanticLabel: answer.isCorrect
              ? 'Correct'
              : 'Incorrect or unanswered',
        ),
      ),
    );
  }
}
