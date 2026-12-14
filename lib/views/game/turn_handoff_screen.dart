import 'package:flutter/material.dart';

import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

class TurnHandoffScreen extends StatelessWidget {
  const TurnHandoffScreen({
    super.key,
    required this.playerName,
    required this.players,
    required this.onReady,
  });

  final String playerName;
  final List<String> players;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pass the phone')),
      body: PageBody(
        isForm: true,
        child: PageList(
          children: [
            const CircleAvatar(child: Icon(Icons.groups)),
            Text(
              'Your turn, $playerName',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text(
              'Pass the phone privately before showing the next question.',
            ),
            Text('Players: ${players.join(', ')}'),
            ElevatedButton(
              onPressed: onReady,
              child: const Text('Ready — show question'),
            ),
          ],
        ),
      ),
    );
  }
}
