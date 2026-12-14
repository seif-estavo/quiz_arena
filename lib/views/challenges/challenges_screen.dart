import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/challenge_repository.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/challenges_view_model.dart';
import '../widgets/challenge_tile.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_command_button.dart';
import 'challenge_details_screen.dart';
import 'create_challenge_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthViewModel>().player?.firebaseUid;
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Friend challenges'),
          actions: const [VoiceCommandButton()],
        ),
        body: const PageBody(
          child: Center(child: Text('Sign in to challenge your friends.')),
        ),
      );
    }
    return ChangeNotifierProvider(
      create: (context) =>
          ChallengesViewModel(context.read<ChallengeRepository>(), uid),
      child: const _Challenges(),
    );
  }
}

class _Challenges extends StatelessWidget {
  const _Challenges();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ChallengesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friend challenges'),
        actions: [
          const VoiceCommandButton(),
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
                    onPressed: () => viewModel.show(received: true),
                    child: const Text('Received'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => viewModel.show(received: false),
                    child: const Text('Sent'),
                  ),
                ),
              ],
            ),
            Text(
              viewModel.showReceived
                  ? 'Received challenges'
                  : 'Sent challenges',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Expanded(child: _list(context, viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, ChallengesViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(child: Text(viewModel.errorMessage!));
    }
    final challenges = viewModel.challenges;
    if (challenges.isEmpty) {
      return const Center(child: Text('No challenges yet.'));
    }
    return ListView.builder(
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
    );
  }
}
