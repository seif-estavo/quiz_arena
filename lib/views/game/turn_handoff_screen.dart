import 'package:flutter/material.dart';

import '../../models/game_setup.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import 'question_screen.dart';

class TurnHandoffScreen extends StatelessWidget {
  const TurnHandoffScreen({super.key, required this.setup});

  final GameSetup setup;

  @override
  Widget build(BuildContext context) {
    final player = setup.playerNames.isEmpty
        ? 'Player 1'
        : setup.playerNames.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Pass the phone')),
      body: PageBody(
        isForm: true,
        child: PageList(
          children: [
            const CircleAvatar(child: Icon(Icons.groups)),
            Text(
              'Your turn, $player',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text(
              'Pass the phone privately before showing the next question.',
            ),
            Text('Players: ${setup.playerNames.join(', ')}'),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => QuestionScreen(setup: setup),
                  ),
                );
              },
              child: const Text('Ready — show question'),
            ),
          ],
        ),
      ),
    );
  }
}
