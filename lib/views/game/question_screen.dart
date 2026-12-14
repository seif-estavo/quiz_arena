import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/game_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../results/pass_results_screen.dart';
import '../results/results_screen.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/answer_options_layout.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_help_button.dart';
import 'turn_handoff_screen.dart';

class QuestionScreen extends StatelessWidget {
  const QuestionScreen({super.key, required this.setup});

  final GameSetup setup;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final progress = context.read<ProgressViewModel>();
        final account = context.read<AuthViewModel>();
        final game = GameViewModel(
          setup,
          onFinished: (match) async {
            final player = account.player;
            if (player != null) await progress.record(match, player.id);
          },
        );
        // Pass-and-play first waits for the player to take the phone.
        if (setup.mode != GameMode.passAndPlay) game.startTurn();
        return game;
      },
      child: const _GameView(),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  static const _letters = ['A', 'B', 'C', 'D'];
  late final GameViewModel _game;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _game = context.read<GameViewModel>()..addListener(_showResultsWhenDone);
  }

  @override
  void dispose() {
    _game.removeListener(_showResultsWhenDone);
    super.dispose();
  }

  void _showResultsWhenDone() {
    if (!_game.isFinished || _leaving) return;
    _leaving = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => _game.setup.mode == GameMode.passAndPlay
            ? PassResultsScreen(results: _game.results)
            : ResultsScreen(match: _game.results.single.match),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameViewModel>();
    final setup = game.setup;
    if (setup.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Question')),
        body: const Center(child: Text('There are no questions to play.')),
      );
    }
    if (game.isWaitingForPlayer) {
      return TurnHandoffScreen(
        playerName: game.playerName,
        players: setup.playerNames,
        onReady: game.startTurn,
      );
    }

    final session = game.session;
    final question = session.question;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Question'),
        actions: const [VoiceHelpButton()],
      ),
      body: PageBody(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.of(context).small),
          child: Column(
            spacing: AppSpacing.of(context).medium,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${setup.category} · ${setup.difficulty}'),
              Text(
                'Question ${session.index + 1} of ${session.questions.length}',
              ),
              if (game.playerName.isNotEmpty)
                Text('Player: ${game.playerName}'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Time: ${game.secondsLeft} s'),
                  Text('Streak: ${session.streak}'),
                  Text('Score: ${session.score}'),
                ],
              ),
              Text(
                question.text,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              AnswerOptionsLayout(
                options: [
                  for (var index = 0; index < question.options.length; index++)
                    AnswerOptionTile(
                      letter: _letters[index],
                      answer: session.removedOptions.contains(index)
                          ? 'Removed'
                          : question.options[index],
                      isSelected: session.chosenOption == index,
                      isCorrect: !session.isAnswered
                          ? null
                          : index == question.correctOption
                          ? true
                          : session.chosenOption == index
                          ? false
                          : null,
                      onTap:
                          session.isAnswered ||
                              session.removedOptions.contains(index)
                          ? null
                          : () => game.answer(index),
                    ),
                ],
              ),
              if (session.isAnswered) ...[
                Text(
                  _feedback(game),
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                ElevatedButton(
                  onPressed: game.next,
                  child: Text(
                    session.isLastQuestion ? 'Finish' : 'Next question',
                  ),
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: session.canUseFiftyFifty
                            ? game.useFiftyFifty
                            : null,
                        child: const Text('50/50'),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: session.canSkip ? game.skip : null,
                        child: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _feedback(GameViewModel game) {
    final session = game.session;
    if (session.chosenOption == null) return 'Time is up.';
    return session.chosenOption == session.question.correctOption
        ? 'Correct! +${session.lastPoints} points'
        : 'Not this time.';
  }
}
