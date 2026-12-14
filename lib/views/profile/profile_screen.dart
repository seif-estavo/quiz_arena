import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../challenges/challenges_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/voice_command_button.dart';
import 'accuracy_view.dart';
import 'match_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    final playerId = context.read<AuthViewModel>().player?.id;
    final progress = context.read<ProgressViewModel>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => progress.load(playerId),
    );
  }

  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AuthViewModel>().player;
    final progress = context.watch<ProgressViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          const VoiceCommandButton(),
          IconButton(
            onPressed: () =>
                _open(SettingsScreen(onToggleTheme: widget.onToggleTheme)),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: PageBody(
        child: PageList(
          children: [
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
                subtitle: const Text('View chart'),
                trailing: Text(
                  '${progress.accuracyPercent.toStringAsFixed(0)}%',
                ),
                onTap: () => _open(AccuracyView(matches: progress.history)),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Matches played'),
                subtitle: const Text('View history'),
                trailing: Text('${progress.history.length}'),
                onTap: () =>
                    _open(MatchHistoryScreen(matches: progress.history)),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_fire_department),
                title: const Text('Current streak'),
                trailing: Text('${progress.streak} days'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events),
                title: const Text('Friend challenges'),
                subtitle: const Text('Sent and received'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(const ChallengesScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
