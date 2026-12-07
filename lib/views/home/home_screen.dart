import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../challenges/challenges_screen.dart';
import '../leaderboards/leaderboards_screen.dart';
import '../packs/packs_screen.dart';
import '../profile/profile_screen.dart';
import '../setup/game_setup_screen.dart';
import '../widgets/mode_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Arena'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) =>
                      ProfileScreen(onToggleTheme: onToggleTheme),
                ),
              );
            },
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const LeaderboardsScreen(),
                ),
              );
            },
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
      body: SafeArea(
        child: ListView(
          children: [
            Text(
              'Welcome to Quiz Arena',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const ListTile(
              leading: Icon(Icons.local_fire_department),
              title: Text('Current streak'),
              subtitle: Text('0 days'),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.today),
                title: Text('Daily challenge'),
                subtitle: Text('A new quiz each day. Coming soon.'),
              ),
            ),
            ModeCard(
              icon: Icons.person,
              title: 'Solo',
              description: 'Test your knowledge against the clock.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const GameSetupScreen(),
                  ),
                );
              },
            ),
            ModeCard(
              icon: Icons.groups,
              title: 'Pass-and-play',
              description: 'Take turns with 2–4 players on this phone.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        const GameSetupScreen(mode: GameMode.passAndPlay),
                  ),
                );
              },
            ),
            ModeCard(
              icon: Icons.emoji_events,
              title: 'Challenge a friend',
              description: 'Compete using the same set of questions.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const ChallengesScreen(),
                  ),
                );
              },
            ),
            ModeCard(
              icon: Icons.library_books,
              title: 'Custom pack',
              description: 'Play a pack of questions created by players.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const PacksScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
