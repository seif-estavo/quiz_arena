import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock/sample_matches.dart';
import '../../logic/reporting_metrics.dart';
import '../../view_models/auth_view_model.dart';
import '../challenges/challenges_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/voice_help_button.dart';
import 'accuracy_view.dart';
import 'match_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final accuracy = ReportingMetrics.overallAccuracyPercent(
      SampleMatches.records,
    );
    final player = context.watch<AuthViewModel>().player;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          const VoiceHelpButton(),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) =>
                      SettingsScreen(onToggleTheme: onToggleTheme),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: PageBody(
        child: PageList(
          children: [
            Text(
              'Player profile (stats are samples)',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(player?.nickname ?? 'Guest'),
                subtitle: Text(
                  player?.isGuest ?? true ? 'Guest on this phone' : 'Signed in',
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: const Text('Accuracy'),
                subtitle: const Text('View sample chart'),
                trailing: Text('${accuracy.toStringAsFixed(0)}%'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          AccuracyView(matches: SampleMatches.records),
                    ),
                  );
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Matches played'),
                subtitle: const Text('View sample history'),
                trailing: Text('${SampleMatches.records.length}'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const MatchHistoryScreen(),
                    ),
                  );
                },
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.local_fire_department),
                title: Text('Current streak'),
                trailing: Text('3 days'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events),
                title: const Text('Friend challenges'),
                subtitle: const Text('Sent and received'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const ChallengesScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
