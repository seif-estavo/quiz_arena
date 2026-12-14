import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../../models/match_record.dart';
import '../results/results_screen.dart';
import '../widgets/page_body.dart';

class MatchHistoryScreen extends StatelessWidget {
  const MatchHistoryScreen({super.key, required this.matches});

  final List<MatchRecord> matches;

  static String _modeName(GameMode mode) => switch (mode) {
    GameMode.solo => 'Solo',
    GameMode.passAndPlay => 'Pass-and-play',
    GameMode.daily => 'Daily',
    GameMode.challenge => 'Challenge',
    GameMode.pack => 'Custom pack',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match history')),
      body: PageBody(
        child: matches.isEmpty
            ? const Center(child: Text('No match history yet.'))
            : ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final match = matches[index];
                  final date = match.completedAt;

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: Text('${match.category} · ${match.difficulty}'),
                      subtitle: Text(
                        '${_modeName(match.mode)} · '
                        '${date.day}/${date.month}/${date.year}\n'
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
