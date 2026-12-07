import 'package:flutter/material.dart';

import '../../models/friend_challenge.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

class ChallengeDetailsScreen extends StatelessWidget {
  const ChallengeDetailsScreen({super.key, required this.challenge});

  final FriendChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sample challenge details')),
      body: PageBody(
        child: PageList(
          children: [
            ListTile(
              title: Text(challenge.isReceived ? 'From' : 'To'),
              trailing: Text(challenge.friendNickname),
            ),
            ListTile(
              title: const Text('Category'),
              subtitle: Text(challenge.category),
            ),
            ListTile(
              title: const Text('Difficulty'),
              trailing: Text(challenge.difficulty),
            ),
            ListTile(
              title: const Text('Questions'),
              trailing: Text('${challenge.questionCount}'),
            ),
            ListTile(
              title: const Text('Status'),
              trailing: Text(challenge.status.name),
            ),
            if (challenge.status == ChallengeStatus.completed) ...[
              ListTile(
                title: const Text('Your score'),
                trailing: Text('${challenge.yourScore ?? 0} pts'),
              ),
              ListTile(
                title: Text('${challenge.friendNickname}’s score'),
                trailing: Text('${challenge.friendScore ?? 0} pts'),
              ),
            ],
            if (challenge.isReceived &&
                challenge.status == ChallengeStatus.pending)
              const ElevatedButton(
                onPressed: null,
                child: Text('Play challenge'),
              ),
          ],
        ),
      ),
    );
  }
}
