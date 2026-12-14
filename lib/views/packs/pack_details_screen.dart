import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/question_pack.dart';
import '../../models/trivia_question.dart';
import '../game/question_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import 'pack_editor_screen.dart';
import 'share_pack_screen.dart';

class PackDetailsScreen extends StatelessWidget {
  const PackDetailsScreen({super.key, required this.pack});

  final QuestionPack pack;

  void _play(BuildContext context) {
    final setup = GameSetup(
      mode: GameMode.pack,
      category: pack.title,
      difficulty: 'Custom',
      questionCount: pack.questions.length,
      questions: [
        for (final question in pack.questions)
          TriviaQuestion(
            text: question.text,
            category: pack.title,
            difficulty: 'custom',
            options: question.options,
            correctOption: question.correctOption,
          ),
      ],
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => QuestionScreen(setup: setup),
      ),
    );
  }

  // Editing and sharing replace the pack, so this screen closes with them.
  void _replaceWith(BuildContext context, Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pack details')),
      body: PageBody(
        child: PageList(
          children: [
            Text(pack.title, style: Theme.of(context).textTheme.headlineSmall),
            ListTile(
              title: const Text('Author'),
              trailing: Text(pack.authorNickname),
            ),
            ListTile(
              title: const Text('Questions'),
              trailing: Text('${pack.questionCount}'),
            ),
            ListTile(
              title: const Text('Visibility'),
              trailing: Text(pack.isShared ? 'Shared' : 'Private'),
            ),
            ElevatedButton(
              onPressed: pack.questions.isEmpty ? null : () => _play(context),
              child: const Text('Play pack'),
            ),
            if (pack.isOwned) ...[
              OutlinedButton(
                onPressed: () =>
                    _replaceWith(context, PackEditorScreen(pack: pack)),
                child: const Text('Edit pack'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _replaceWith(context, SharePackScreen(pack: pack)),
                icon: const Icon(Icons.share),
                label: const Text('Share pack'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
