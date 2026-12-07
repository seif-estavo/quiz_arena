import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../game/question_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily challenge preview')),
      body: PageBody(
        child: PageList(
          children: [
            Text(
              'A fresh challenge every day',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.today),
                title: Text('General Knowledge'),
                subtitle: Text('10 questions · Easy · Sample challenge'),
              ),
            ),
            const Text('Your daily completion and streak will appear here.'),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => QuestionScreen(
                      setup: GameSetup(
                        mode: GameMode.solo,
                        category: 'Daily challenge',
                        difficulty: 'Easy',
                        questionCount: 10,
                      ),
                    ),
                  ),
                );
              },
              child: const Text('Preview daily challenge'),
            ),
          ],
        ),
      ),
    );
  }
}
