import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/trivia_repository.dart';
import '../../logic/game_rules.dart';
import '../../logic/match_ids.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/trivia_category.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../../view_models/setup_view_model.dart';
import '../game/question_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/page_list.dart';
import '../widgets/voice_command_button.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          SetupViewModel(context.read<TriviaRepository>())..loadCategories(),
      child: const _Daily(),
    );
  }
}

class _Daily extends StatefulWidget {
  const _Daily();

  @override
  State<_Daily> createState() => _DailyState();
}

class _DailyState extends State<_Daily> {
  @override
  void initState() {
    super.initState();
    // To know whether today's challenge was already played.
    final playerId = context.read<AuthViewModel>().player?.id;
    final progress = context.read<ProgressViewModel>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => progress.load(playerId),
    );
  }

  /// Every phone picks the same category for the same date.
  TriviaCategory _categoryFor(DateTime day, List<TriviaCategory> categories) {
    final dayNumber =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return categories[dayNumber % categories.length];
  }

  Future<void> _play(TriviaCategory category, String matchId) async {
    final viewModel = context.read<SetupViewModel>();
    final questions = await viewModel.fetchQuestions(
      categoryId: category.id,
      difficulty: GameRules.dailyDifficulty,
      count: GameRules.dailyQuestionCount,
    );
    if (!mounted) return;
    if (questions == null) {
      final message = viewModel.errorMessage;
      if (message != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => QuestionScreen(
          setup: GameSetup(
            mode: GameMode.daily,
            category: category.name,
            difficulty: GameRules.dailyDifficulty,
            questionCount: questions.length,
            questions: questions,
            matchId: matchId,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupViewModel>();
    final progress = context.watch<ProgressViewModel>();
    final player = context.watch<AuthViewModel>().player;
    final today = clock.now();
    final matchId = player == null ? null : dailyMatchId(today, player.id);
    final done = matchId == null ? null : progress.find(matchId);
    final category = viewModel.categories.isEmpty
        ? null
        : _categoryFor(today, viewModel.categories);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily challenge'),
        actions: const [VoiceCommandButton()],
      ),
      body: PageBody(
        child: PageList(
          children: [
            Text(
              'A fresh challenge every day',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (viewModel.isLoadingCategories)
              const LinearProgressIndicator()
            else if (category == null) ...[
              Text(viewModel.errorMessage ?? 'No categories found.'),
              OutlinedButton(
                onPressed: viewModel.loadCategories,
                child: const Text('Try again'),
              ),
            ] else
              Card(
                child: ListTile(
                  leading: const Icon(Icons.today),
                  title: Text(category.name),
                  subtitle: const Text(
                    '${GameRules.dailyQuestionCount} questions · '
                    '${GameRules.dailyDifficulty}',
                  ),
                ),
              ),
            Text('Current streak: ${progress.streak} days'),
            if (done != null)
              Text('Done for today: ${done.score} points.')
            else
              ElevatedButton(
                onPressed:
                    category == null || matchId == null || viewModel.isStarting
                    ? null
                    : () => _play(category, matchId),
                child: Text(
                  viewModel.isStarting
                      ? 'Loading questions…'
                      : 'Play today’s challenge',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
