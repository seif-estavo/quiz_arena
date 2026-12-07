import 'package:flutter/material.dart';

import '../../models/leaderboard_entry.dart';
import '../widgets/leaderboard_row.dart';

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
      appBar: AppBar(title: const Text('Leaderboards')),
      body: SafeArea(
        child: Column(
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
