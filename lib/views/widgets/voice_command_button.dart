import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/voice_commands.dart';
import '../../models/game_mode.dart';
import '../../services/voice_service.dart';
import '../challenges/challenges_screen.dart';
import '../home/daily_challenge_screen.dart';
import '../leaderboards/leaderboards_screen.dart';
import '../packs/packs_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../setup/game_setup_screen.dart';
import 'theme_toggle.dart';

/// The microphone in the app bar: listens once and does what was said.
class VoiceCommandButton extends StatelessWidget {
  const VoiceCommandButton({super.key, this.onWords, this.help = _help});

  static const _help =
      'Say: solo, pass and play, daily challenge, challenges, packs, '
      'leaderboards, profile, settings, home or back.';

  /// Lets a screen use the words itself. Returns false to leave them to the
  /// navigation commands.
  final bool Function(String words)? onWords;
  final String help;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Voice command help',
      icon: const Icon(Icons.mic_none),
      onPressed: () => _listen(context),
    );
  }

  Future<void> _listen(BuildContext context) async {
    final words = await showDialog<String>(
      context: context,
      builder: (context) => _VoiceDialog(help: help),
    );
    // Null means the dialog was closed without speaking.
    if (words == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (words.isEmpty) {
      _say(messenger, 'Nothing heard. Check the microphone permission.');
      return;
    }
    if (onWords?.call(words) ?? false) return;
    final command = parseVoiceCommand(words);
    if (command == null) {
      _say(messenger, 'Heard “$words”, which is not a command.');
      return;
    }
    _run(context, command);
  }

  void _say(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _run(BuildContext context, VoiceCommand command) {
    final navigator = Navigator.of(context);
    final toggleTheme =
        command == VoiceCommand.profile || command == VoiceCommand.settings
        ? ThemeToggle.of(context)
        : null;
    final Widget? screen = switch (command) {
      VoiceCommand.home || VoiceCommand.back => null,
      VoiceCommand.solo => const GameSetupScreen(),
      VoiceCommand.passAndPlay => const GameSetupScreen(
        mode: GameMode.passAndPlay,
      ),
      VoiceCommand.daily => const DailyChallengeScreen(),
      VoiceCommand.challenges => const ChallengesScreen(),
      VoiceCommand.packs => const PacksScreen(),
      VoiceCommand.leaderboards => const LeaderboardsScreen(),
      VoiceCommand.profile => ProfileScreen(onToggleTheme: toggleTheme!),
      VoiceCommand.settings => SettingsScreen(onToggleTheme: toggleTheme!),
    };
    if (screen != null) {
      navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
    } else if (command == VoiceCommand.home) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      navigator.maybePop();
    }
  }
}

class _VoiceDialog extends StatefulWidget {
  const _VoiceDialog({required this.help});

  final String help;

  @override
  State<_VoiceDialog> createState() => _VoiceDialogState();
}

class _VoiceDialogState extends State<_VoiceDialog> {
  bool _isListening = false;

  Future<void> _speak() async {
    setState(() => _isListening = true);
    final words = await context.read<VoiceService>().listen();
    // The dialog may have been closed while listening.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.pop(context, words ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Voice commands'),
      content: Text(widget.help),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          onPressed: _isListening ? null : _speak,
          icon: const Icon(Icons.mic),
          label: Text(_isListening ? 'Listening…' : 'Speak'),
        ),
      ],
    );
  }
}
