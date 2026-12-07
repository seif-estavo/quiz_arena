import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          children: [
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
