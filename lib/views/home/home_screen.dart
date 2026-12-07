import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../challenges/challenges_screen.dart';
import '../leaderboards/leaderboards_screen.dart';
import '../packs/packs_screen.dart';
import '../profile/profile_screen.dart';
import '../setup/game_setup_screen.dart';
import '../widgets/mode_card.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/responsive_card_layout.dart';
import '../widgets/voice_help_button.dart';
import 'daily_challenge_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Arena'),
        actions: [
          const VoiceHelpButton(),
          IconButton(
            onPressed: () =>
                _open(context, ProfileScreen(onToggleTheme: onToggleTheme)),
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
          ),
          IconButton(
            onPressed: () => _open(context, const LeaderboardsScreen()),
            icon: const Icon(Icons.leaderboard),
            tooltip: 'Leaderboards',
          ),
          IconButton(
            onPressed: onToggleTheme,
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle light and dark theme',
          ),
        ],
      ),
      body: PageBody(
        child: PageList(
          children: [
            Text(
              'Welcome to Quiz Arena',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const ListTile(
              leading: Icon(Icons.local_fire_department),
              title: Text('Current streak'),
              subtitle: Text('0 days · Sample data'),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.today),
                title: const Text('Daily challenge'),
                subtitle: const Text('A fresh quiz every day'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, const DailyChallengeScreen()),
              ),
            ),
            ResponsiveCardLayout(
              children: [
                ModeCard(
                  icon: Icons.person,
                  title: 'Solo',
                  description: 'Test your knowledge against the clock.',
                  onTap: () => _open(context, const GameSetupScreen()),
                ),
                ModeCard(
                  icon: Icons.groups,
                  title: 'Pass-and-play',
                  description: 'Take turns with 2–4 players on this phone.',
                  onTap: () => _open(
                    context,
                    const GameSetupScreen(mode: GameMode.passAndPlay),
                  ),
                ),
                ModeCard(
                  icon: Icons.emoji_events,
                  title: 'Challenge a friend',
                  description: 'Compete using the same set of questions.',
                  onTap: () => _open(context, const ChallengesScreen()),
                ),
                ModeCard(
                  icon: Icons.library_books,
                  title: 'Custom pack',
                  description: 'Play a pack of questions created by players.',
                  onTap: () => _open(context, const PacksScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
