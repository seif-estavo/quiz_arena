import 'package:flutter/material.dart';

import '../../models/player_result.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import 'review_screen.dart';

/// Ranks the players of a pass-and-play game: most points first, then least
/// time.
class PassResultsScreen extends StatelessWidget {
  const PassResultsScreen({super.key, required this.results});

  final List<PlayerResult> results;

  @override
  Widget build(BuildContext context) {
    int compare(PlayerResult a, PlayerResult b) {
      final byScore = b.match.score.compareTo(a.match.score);
      return byScore != 0
          ? byScore
          : a.match.totalSeconds.compareTo(b.match.totalSeconds);
    }

    final ranked = [...results]..sort(compare);

    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: PageBody(
        child: PageList(
          children: [
            for (final result in ranked)
              Card(
                child: ListTile(
                  // Players with equal score and time share a place.
                  leading: CircleAvatar(
                    child: Text(
                      '${ranked.where((other) => compare(other, result) < 0).length + 1}',
                    ),
                  ),
                  title: Text(result.name),
                  subtitle: Text(
                    '${result.match.correctCount} of '
                    '${result.match.answers.length} correct · '
                    '${result.match.totalSeconds} s',
                  ),
                  trailing: Text('${result.match.score} pts'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          ReviewScreen(answers: result.match.answers),
                    ),
                  ),
                ),
              ),
            const Text('Tap a player to review their answers.'),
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
