import 'package:flutter/material.dart';

import '../../models/question_pack.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share pack preview')),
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
            Text(
              _shareWithCommunity
                  ? 'Visibility preview: Shared'
                  : 'Visibility preview: Private',
            ),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cloud sharing is not available yet.'),
                  ),
                );
              },
              child: const Text('Save sharing choice'),
            ),
          ],
        ),
      ),
    );
  }
}
