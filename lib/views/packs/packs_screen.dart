import 'package:flutter/material.dart';

import '../../data/mock/sample_packs.dart';
import '../../theme/app_spacing.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_help_button.dart';
import 'pack_details_screen.dart';
import 'pack_editor_screen.dart';

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key});

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  bool _showMyPacks = true;

  @override
  Widget build(BuildContext context) {
    final packs = SamplePacks.records.where((pack) {
      return _showMyPacks ? pack.isOwned : pack.isShared && !pack.isOwned;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Question packs'),
        actions: [
          const VoiceHelpButton(),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const PackEditorScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Create pack',
          ),
        ],
      ),
      body: PageBody(
        child: Column(
          spacing: AppSpacing.of(context).medium,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _showMyPacks = true;
                      });
                    },
                    child: const Text('My packs'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _showMyPacks = false;
                      });
                    },
                    child: const Text('Community'),
                  ),
                ),
              ],
            ),
            Text(
              _showMyPacks ? 'Sample personal packs' : 'Sample community packs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: packs.length,
                itemBuilder: (context, index) {
                  final pack = packs[index];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        pack.isShared ? Icons.public : Icons.lock_outline,
                      ),
                      title: Text(pack.title),
                      subtitle: Text(
                        'By ${pack.authorNickname}\n'
                        '${pack.questionCount} questions · '
                        '${pack.isShared ? 'Shared' : 'Private'}',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => PackDetailsScreen(pack: pack),
                          ),
                        );
                      },
                      trailing: pack.isOwned
                          ? IconButton(
                              onPressed: pack.questions.isEmpty
                                  ? null
                                  : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (context) =>
                                              PackEditorScreen(pack: pack),
                                        ),
                                      );
                                    },
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit pack',
                            )
                          : const IconButton(
                              onPressed: null,
                              icon: Icon(Icons.download),
                              tooltip: 'Download pack',
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
