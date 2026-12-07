import 'package:flutter/material.dart';

import '../../models/friend_challenge.dart';

class ChallengeTile extends StatelessWidget {
  const ChallengeTile({
    super.key,
    required this.challenge,
    required this.onTap,
  });

  final FriendChallenge challenge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(challenge.isReceived ? Icons.inbox : Icons.send),
        title: Text(
          '${challenge.isReceived ? 'From' : 'To'} ${challenge.friendNickname}',
        ),
        subtitle: Text(
          '${challenge.category} · ${challenge.difficulty}\n'
          '${challenge.questionCount} questions · ${challenge.status.name}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
