import 'package:flutter/material.dart';

class AnswerOptionTile extends StatelessWidget {
  const AnswerOptionTile({
    super.key,
    required this.letter,
    required this.answer,
    required this.isSelected,
    required this.onTap,
    this.isCorrect,
  });

  final String letter;
  final String answer;
  final bool isSelected;
  final VoidCallback? onTap;

  /// Set once the question is answered, on the tiles worth marking.
  final bool? isCorrect;

  @override
  Widget build(BuildContext context) {
    Widget? mark;
    if (isCorrect == true) {
      mark = const Icon(Icons.check_circle, semanticLabel: 'Correct answer');
    } else if (isCorrect == false) {
      mark = const Icon(Icons.cancel, semanticLabel: 'Wrong answer');
    } else if (isSelected) {
      mark = const Icon(Icons.check_circle);
    }

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(letter)),
        title: Text(answer),
        selected: isSelected,
        enabled: onTap != null,
        trailing: mark,
        onTap: onTap,
      ),
    );
  }
}
