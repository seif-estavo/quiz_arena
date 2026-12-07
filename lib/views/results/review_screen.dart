import 'package:flutter/material.dart';

import '../../models/match_answer.dart';
import '../widgets/answer_review_tile.dart';
import '../widgets/page_body.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.answers});

  final List<MatchAnswer> answers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Answer review')),
      body: PageBody(
        child: ListView.builder(
          itemCount: answers.length,
          itemBuilder: (context, index) {
            return AnswerReviewTile(answer: answers[index]);
          },
        ),
      ),
    );
  }
}
