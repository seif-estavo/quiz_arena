import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/pack_repository.dart';
import '../../models/question_pack.dart';
import '../../view_models/auth_view_model.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

class SharePackScreen extends StatefulWidget {
  const SharePackScreen({super.key, required this.pack});

  final QuestionPack pack;

  @override
  State<SharePackScreen> createState() => _SharePackScreenState();
}

class _SharePackScreenState extends State<SharePackScreen> {
  late bool _shareWithCommunity;

  @override
  void initState() {
    super.initState();
    _shareWithCommunity = widget.pack.isShared;
  }

  Future<void> _save() async {
    final player = context.read<AuthViewModel>().player;
    final messenger = ScaffoldMessenger.of(context);
    if (player == null || player.isGuest) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sign in to share packs.')),
      );
      return;
    }
    final pack = widget.pack;
    await context.read<PackRepository>().save(
      QuestionPack(
        id: pack.id,
        title: pack.title,
        authorNickname: player.nickname,
        questionCount: pack.questionCount,
        isOwned: true,
        isShared: _shareWithCommunity,
        questions: pack.questions,
      ),
      playerId: player.id,
    );
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Saved. Changes upload when you are online.'),
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share pack')),
      body: PageBody(
        isForm: true,
        child: PageList(
          children: [
            Text(
              widget.pack.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${widget.pack.questionCount} questions · By ${widget.pack.authorNickname}',
            ),
            SwitchListTile(
              title: const Text('Share with community'),
              subtitle: const Text('Let other players find this question pack'),
              value: _shareWithCommunity,
              onChanged: (value) => setState(() => _shareWithCommunity = value),
            ),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save sharing choice'),
            ),
          ],
        ),
      ),
    );
  }
}
