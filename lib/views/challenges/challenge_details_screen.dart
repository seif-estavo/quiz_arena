import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/challenge_outcome.dart';
import '../../logic/match_ids.dart';
import '../../models/friend_challenge.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../game/question_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';

class ChallengeDetailsScreen extends StatelessWidget {
  const ChallengeDetailsScreen({super.key, required this.challenge});

  final FriendChallenge challenge;

  void _play(BuildContext context, String matchId) {
    final setup = GameSetup(
      mode: GameMode.challenge,
      category: challenge.category,
      difficulty: challenge.difficulty,
      questionCount: challenge.questions.length,
      questions: challenge.questions,
      matchId: matchId,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => QuestionScreen(setup: setup),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AuthViewModel>().player;
    final matchId = player == null
        ? null
        : challengeMatchId(challenge.id, player.id);
    // A result played offline is on this phone before it is in the cloud.
    final local = matchId == null
        ? null
        : context.watch<ProgressViewModel>().find(matchId);
    final yourScore = challenge.yourScore ?? local?.score;

    return Scaffold(
      appBar: AppBar(title: const Text('Challenge details')),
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
              title: const Text('Your score'),
              trailing: Text(
                yourScore == null ? 'Not played' : '$yourScore pts',
              ),
            ),
            ListTile(
              title: Text('${challenge.friendNickname}’s score'),
              trailing: Text(
                challenge.friendScore == null
                    ? 'Waiting'
                    : '${challenge.friendScore} pts',
              ),
            ),
            if (challenge.status == ChallengeStatus.completed)
              Text(
                _outcome(),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            if (yourScore == null && matchId != null)
              ElevatedButton(
                onPressed: challenge.questions.isEmpty
                    ? null
                    : () => _play(context, matchId),
                child: const Text('Play challenge'),
              ),
          ],
        ),
      ),
    );
  }

  String _outcome() {
    final outcome = compareResults(
      yourScore: challenge.yourScore ?? 0,
      yourSeconds: challenge.yourSeconds ?? 0,
      friendScore: challenge.friendScore ?? 0,
      friendSeconds: challenge.friendSeconds ?? 0,
    );
    return switch (outcome) {
      ChallengeOutcome.won => 'You won!',
      ChallengeOutcome.lost => '${challenge.friendNickname} won.',
      ChallengeOutcome.draw => 'It’s a draw.',
    };
  }
}
