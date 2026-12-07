import 'package:flutter/material.dart';

import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/question_pack.dart';
import '../game/question_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import 'pack_editor_screen.dart';
import 'share_pack_screen.dart';

class PackDetailsScreen extends StatelessWidget {
  const PackDetailsScreen({super.key, required this.pack});

  final QuestionPack pack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sample pack details')),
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
              onPressed: pack.questions.isEmpty
                  ? null
                  : () {
                      final setup = GameSetup(
                        mode: GameMode.solo,
                        category: pack.title,
                        difficulty: 'Custom pack',
                        questionCount: pack.questions.length,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => QuestionScreen(
                            setup: setup,
                            previewQuestion: pack.questions.first,
                          ),
                        ),
                      );
                    },
              child: const Text('Preview first question'),
            ),
            if (pack.isOwned) ...[
              OutlinedButton(
                onPressed: pack.questions.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => PackEditorScreen(pack: pack),
                          ),
                        );
                      },
                child: const Text('Edit pack'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SharePackScreen(pack: pack),
                    ),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Share pack'),
              ),
            ] else
              const OutlinedButton(
                onPressed: null,
                child: Text('Download pack'),
              ),
          ],
        ),
      ),
    );
  }
}
