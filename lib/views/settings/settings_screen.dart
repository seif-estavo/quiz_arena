import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../../view_models/settings_view_model.dart';
import '../auth/login_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/voice_command_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  Future<void> _leave(BuildContext context) async {
    final left = await context.read<AuthViewModel>().signOut();
    if (!left || !context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (context) => LoginScreen(onToggleTheme: onToggleTheme),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final player = context.watch<AuthViewModel>().player;
    final isGuest = player?.isGuest ?? true;
    final settings = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [VoiceCommandButton()],
      ),
      body: PageBody(
        child: PageList(
          children: [
            Text('Account', style: theme.textTheme.titleLarge),
            ListTile(
              leading: Icon(isGuest ? Icons.login : Icons.logout),
              title: Text(
                isGuest ? 'Sign in or create an account' : 'Sign out',
              ),
              subtitle: Text(
                isGuest
                    ? 'Playing as a guest'
                    : 'Signed in as ${player!.nickname}',
              ),
              onTap: () => _leave(context),
            ),
            Text('Appearance', style: theme.textTheme.titleLarge),
            SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: const Text('Remember my theme choice'),
              value: theme.brightness == Brightness.dark,
              onChanged: (_) => onToggleTheme(),
            ),
            Text('Voice', style: theme.textTheme.titleLarge),
            SwitchListTile(
              title: const Text('Read questions aloud'),
              subtitle: const Text('Read the question and its four options'),
              value: settings.readAloud,
              onChanged: settings.setReadAloud,
            ),
            SwitchListTile(
              title: const Text('Voice answers'),
              subtitle: const Text('Answer using speech'),
              value: settings.voiceAnswers,
              onChanged: settings.setVoiceAnswers,
            ),
            Text('Reminders', style: theme.textTheme.titleLarge),
            SwitchListTile(
              title: const Text('Daily challenge reminder'),
              subtitle: const Text('Every day at 10:00'),
              value: settings.dailyReminder,
              onChanged: settings.setDailyReminder,
            ),
            SwitchListTile(
              title: const Text('Streak reminder'),
              subtitle: const Text('At 20:00 when your streak would end'),
              value: settings.streakReminder,
              onChanged: settings.setStreakReminder,
            ),
          ],
        ),
      ),
    );
  }
}
