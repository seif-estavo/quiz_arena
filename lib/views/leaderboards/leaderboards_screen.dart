import 'package:flutter/material.dart';

import '../../models/leaderboard_entry.dart';
import '../../theme/app_spacing.dart';
import '../widgets/leaderboard_row.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_help_button.dart';

class LeaderboardsScreen extends StatefulWidget {
  const LeaderboardsScreen({super.key});

  @override
  State<LeaderboardsScreen> createState() => _LeaderboardsScreenState();
}

class _LeaderboardsScreenState extends State<LeaderboardsScreen> {
  bool _showWeekly = false;

  // Separate sample lists for layout preview, not live cloud rankings.
  static const _globalEntries = [
    LeaderboardEntry(nickname: 'Mona', score: 4200),
    LeaderboardEntry(nickname: 'Omar', score: 3800),
    LeaderboardEntry(nickname: 'Nour', score: 3400),
  ];
  static const _weeklyEntries = [
    LeaderboardEntry(nickname: 'Nour', score: 950),
    LeaderboardEntry(nickname: 'Mona', score: 800),
    LeaderboardEntry(nickname: 'Omar', score: 650),
  ];

  @override
  Widget build(BuildContext context) {
    final entries = _showWeekly ? _weeklyEntries : _globalEntries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        actions: const [VoiceHelpButton()],
      ),
      body: PageBody(
        child: Column(
          spacing: AppSpacing.of(context).medium,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _showWeekly = false;
                      });
                    },
                    child: const Text('Global'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _showWeekly = true;
                      });
                    },
                    child: const Text('Weekly'),
                  ),
                ),
              ],
            ),
            Text(
              _showWeekly ? 'Sample weekly rankings' : 'Sample global rankings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  return LeaderboardRow(rank: index + 1, entry: entries[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
