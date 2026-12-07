import 'package:flutter/material.dart';

import '../../data/mock/sample_challenges.dart';
import '../../theme/app_spacing.dart';
import '../widgets/challenge_tile.dart';
import '../widgets/page_body.dart';
import 'challenge_details_screen.dart';
import 'create_challenge_screen.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  bool _showReceived = true;

  @override
  Widget build(BuildContext context) {
    final challenges = SampleChallenges.records
        .where((challenge) => challenge.isReceived == _showReceived)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friend challenges'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const CreateChallengeScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Create challenge',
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
                        _showReceived = true;
                      });
                    },
                    child: const Text('Received'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _showReceived = false;
                      });
                    },
                    child: const Text('Sent'),
                  ),
                ),
              ],
            ),
            Text(
              _showReceived
                  ? 'Sample received challenges'
                  : 'Sample sent challenges',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: challenges.length,
                itemBuilder: (context, index) {
                  final challenge = challenges[index];
                  return ChallengeTile(
                    challenge: challenge,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              ChallengeDetailsScreen(challenge: challenge),
                        ),
                      );
                    },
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
