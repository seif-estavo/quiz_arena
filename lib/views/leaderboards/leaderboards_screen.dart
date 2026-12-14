import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/leaderboard_repository.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/leaderboard_view_model.dart';
import '../widgets/leaderboard_row.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_command_button.dart';

class LeaderboardsScreen extends StatelessWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = context.watch<AuthViewModel>().player?.isGuest ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        actions: const [VoiceCommandButton()],
      ),
      body: PageBody(
        child: isGuest
            ? const Center(child: Text('Sign in to see the leaderboards.'))
            : ChangeNotifierProvider(
                create: (context) =>
                    LeaderboardViewModel(context.read<LeaderboardRepository>())
                      ..show(weekly: false),
                child: const _Boards(),
              ),
      ),
    );
  }
}

class _Boards extends StatelessWidget {
  const _Boards();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LeaderboardViewModel>();

    return Column(
      spacing: AppSpacing.of(context).medium,
      children: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => viewModel.show(weekly: false),
                child: const Text('Global'),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => viewModel.show(weekly: true),
                child: const Text('Weekly'),
              ),
            ),
          ],
        ),
        Text(
          viewModel.showWeekly ? 'This week' : 'All time',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Expanded(child: _list(context, viewModel)),
      ],
    );
  }

  Widget _list(BuildContext context, LeaderboardViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(child: Text(viewModel.errorMessage!));
    }
    if (viewModel.entries.isEmpty) {
      return const Center(
        child: Text('No scores yet. Play a solo game to appear here.'),
      );
    }
    return ListView.builder(
      itemCount: viewModel.entries.length,
      itemBuilder: (context, index) =>
          LeaderboardRow(rank: index + 1, entry: viewModel.entries[index]),
    );
  }
}
