import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../auth/login_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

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

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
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
            const SwitchListTile(
              title: Text('Read questions aloud'),
              subtitle: Text('Read the question and its four options'),
              value: false,
              onChanged: null,
            ),
            const SwitchListTile(
              title: Text('Voice answers'),
              subtitle: Text('Answer using speech'),
              value: false,
              onChanged: null,
            ),
            Text('Reminders', style: theme.textTheme.titleLarge),
            const SwitchListTile(
              title: Text('Daily challenge reminder'),
              value: false,
              onChanged: null,
            ),
            const SwitchListTile(
              title: Text('Streak reminder'),
              subtitle: Text('Remind me before my streak ends'),
              value: false,
              onChanged: null,
            ),
          ],
        ),
      ),
    );
  }
}
