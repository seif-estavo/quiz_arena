import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/voice_commands.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../services/voice_service.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/game_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../../view_models/settings_view_model.dart';
import '../results/pass_results_screen.dart';
import '../results/results_screen.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/answer_options_layout.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_command_button.dart';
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
  late final VoiceService _voice;
  bool _leaving = false;
  bool _isListening = false;

  /// The question already handled, so it is read aloud only once.
  String? _spokenKey;

  @override
  void initState() {
    super.initState();
    _voice = context.read<VoiceService>();
    _game = context.read<GameViewModel>()..addListener(_onGameChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onGameChanged());
  }

  @override
  void dispose() {
    _game.removeListener(_onGameChanged);
    _voice.stop();
    super.dispose();
  }

  String get _questionKey => '${_game.playerName}/${_game.session.index}';

  bool get _isQuestionOpen =>
      !_game.isFinished &&
      !_game.isWaitingForPlayer &&
      _game.setup.questions.isNotEmpty &&
      !_game.session.isAnswered;

  void _onGameChanged() {
    if (!mounted) return;
    _showResultsWhenDone();
    if (!_isQuestionOpen) {
      if (_spokenKey == _questionKey) _voice.stop();
      return;
    }
    if (_spokenKey == _questionKey) return;
    _spokenKey = _questionKey;
    if (context.read<SettingsViewModel>().readAloud) _readAloud();
  }

  void _readAloud() {
    final session = _game.session;
    final options = [
      for (var index = 0; index < session.question.options.length; index++)
        if (!session.removedOptions.contains(index))
          '${_letters[index]}. ${session.question.options[index]}.',
    ];
    _voice.speak('${session.question.text} ${options.join(' ')}');
  }

  Future<void> _answerByVoice() async {
    final key = _questionKey;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isListening = true);
    final words = await _voice.listen();
    if (!mounted) return;
    setState(() => _isListening = false);
    // Too late: the time ran out or the question changed while listening.
    if (!_isQuestionOpen || key != _questionKey) return;
    if (words != null && _handleWords(words)) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          words == null
              ? 'Nothing heard. Check the microphone permission.'
              : 'Heard “$words”. Say A, B, C, D or the answer.',
        ),
      ),
    );
  }

  /// Answers or acts on the question. False leaves the words to the
  /// navigation commands.
  bool _handleWords(String words) {
    final session = _game.session;
    if (_isQuestionOpen && context.read<SettingsViewModel>().voiceAnswers) {
      final option = parseSpokenAnswer(
        words,
        session.question.options,
        removed: session.removedOptions,
      );
      if (option != null) {
        _game.answer(option);
        return true;
      }
    }
    switch (parseQuestionCommand(words)) {
      case QuestionCommand.read when _isQuestionOpen:
        _readAloud();
      case QuestionCommand.fiftyFifty when _isQuestionOpen:
        _game.useFiftyFifty();
      case QuestionCommand.skip when _isQuestionOpen:
        _game.skip();
      case QuestionCommand.next when session.isAnswered:
        _game.next();
      default:
        // Only leaving is allowed from here, so a misheard word cannot.
        final command = parseVoiceCommand(words);
        return command != VoiceCommand.home && command != VoiceCommand.back;
    }
    return true;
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
        actions: [
          VoiceCommandButton(
            onWords: _handleWords,
            help:
                'Say A, B, C, D or the answer. You can also say: read '
                'question, fifty fifty, skip, next, home or back.',
          ),
        ],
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
              if (!session.isAnswered)
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _readAloud,
                        icon: const Icon(Icons.volume_up),
                        label: const Text('Read aloud'),
                      ),
                    ),
                    if (context.watch<SettingsViewModel>().voiceAnswers)
                      Expanded(
                        child: TextButton.icon(
                          onPressed: _isListening ? null : _answerByVoice,
                          icon: const Icon(Icons.mic),
                          label: Text(
                            _isListening ? 'Listening…' : 'Answer by voice',
                          ),
                        ),
                      ),
                  ],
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
