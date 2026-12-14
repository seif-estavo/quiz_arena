import 'package:flutter/material.dart';

import '../../models/match_record.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/voice_command_button.dart';
import 'review_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.match});

  final MatchRecord match;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: const [VoiceCommandButton()],
      ),
      body: PageBody(
        child: PageList(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events),
                title: const Text('Final score'),
                subtitle: Text('${match.score} points'),
              ),
            ),
            ListTile(
              title: const Text('Correct answers'),
              trailing: Text('${match.correctCount} / ${match.answers.length}'),
            ),
            ListTile(
              title: const Text('Accuracy'),
              trailing: Text('${match.accuracyPercent.toStringAsFixed(0)}%'),
            ),
            ListTile(
              title: const Text('Total time'),
              trailing: Text('${match.totalSeconds} s'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => ReviewScreen(answers: match.answers),
                  ),
                );
              },
              child: const Text('Review answers'),
            ),
            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
