import 'package:flutter/material.dart';

import '../../data/mock/sample_matches.dart';
import '../../models/game_mode.dart';
import '../results/results_screen.dart';
import '../widgets/page_body.dart';

class MatchHistoryScreen extends StatelessWidget {
  const MatchHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final matches = SampleMatches.records;

    return Scaffold(
      appBar: AppBar(title: const Text('Sample match history')),
      body: PageBody(
        child: ListView.builder(
          itemCount: matches.length,
          itemBuilder: (context, index) {
            final match = matches[index];
            final date = match.completedAt;
            final mode = match.mode == GameMode.solo ? 'Solo' : 'Pass-and-play';

            return Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text('${match.category} · ${match.difficulty}'),
                subtitle: Text(
                  '$mode · ${date.day}/${date.month}/${date.year}\n'
                  '${match.correctCount}/${match.answers.length} correct',
                ),
                trailing: Text('${match.score} pts'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => ResultsScreen(match: match),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
