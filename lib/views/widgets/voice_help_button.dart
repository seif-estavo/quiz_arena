import 'package:flutter/material.dart';

class VoiceHelpButton extends StatelessWidget {
  const VoiceHelpButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Voice command help',
      icon: const Icon(Icons.mic_none),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Voice controls preview'),
            content: const Text(
              'Planned commands: Solo, pass-and-play, leaderboards, profile, '
              'question packs, read question, option A, B, C or D, and back.\n\n'
              'This milestone shows the controls; speech recognition is not connected yet.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }
}
