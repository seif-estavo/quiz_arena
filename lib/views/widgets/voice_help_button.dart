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
            title: const Text('Voice controls'),
            content: const Text(
              'Questions and their four options are read aloud.\n\n'
              'To answer, tap “Answer by voice” and say “A”, “option B”, or '
              'the answer itself. Both can be turned off in Settings.',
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
