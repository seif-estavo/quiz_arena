import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock/sample_game_options.dart';
import '../../data/repositories/trivia_repository.dart';
import '../../logic/input_validators.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/trivia_category.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/setup_view_model.dart';
import '../game/question_screen.dart';
import '../game/turn_handoff_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/player_names_editor.dart';
import '../widgets/voice_help_button.dart';

class GameSetupScreen extends StatelessWidget {
  const GameSetupScreen({super.key, this.mode = GameMode.solo});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    // The view model lives as long as this screen.
    return ChangeNotifierProvider(
      create: (context) =>
          SetupViewModel(context.read<TriviaRepository>())..loadCategories(),
      child: _GameSetupForm(mode: mode),
    );
  }
}

class _GameSetupForm extends StatefulWidget {
  const _GameSetupForm({required this.mode});

  final GameMode mode;

  @override
  State<_GameSetupForm> createState() => _GameSetupFormState();
}

class _GameSetupFormState extends State<_GameSetupForm> {
  final _formKey = GlobalKey<FormState>();
  final _questionCountController = TextEditingController(text: '10');
  final _playerControllers = List.generate(4, (_) => TextEditingController());
  int _playerCount = 2;
  TriviaCategory? _category;
  String? _difficulty;

  Future<void> _startGame() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<SetupViewModel>();
    final count = int.parse(_questionCountController.text.trim());
    final playerNames = widget.mode == GameMode.passAndPlay
        ? _playerControllers
              .take(_playerCount)
              .map((controller) => controller.text.trim())
              .toList()
        : <String>[];
    final questions = await viewModel.fetchQuestions(
      categoryId: _category!.id,
      difficulty: _difficulty!,
      count: count,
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

    final setup = GameSetup(
      mode: widget.mode,
      category: _category!.name,
      difficulty: _difficulty!,
      questionCount: count,
      playerNames: playerNames,
      questions: questions,
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => widget.mode == GameMode.passAndPlay
            ? TurnHandoffScreen(setup: setup)
            : QuestionScreen(setup: setup),
      ),
    );
  }

  @override
  void dispose() {
    _questionCountController.dispose();
    for (final controller in _playerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupViewModel>();

    return Scaffold(
      appBar: AppBar(
        actions: const [VoiceHelpButton()],
        title: Text(
          widget.mode == GameMode.solo
              ? 'Solo game setup'
              : 'Pass-and-play setup',
        ),
      ),
      body: PageBody(
        isForm: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.of(context).small),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: AppSpacing.of(context).medium,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (viewModel.isLoadingCategories)
                  const LinearProgressIndicator()
                else if (viewModel.categories.isEmpty) ...[
                  Text(viewModel.errorMessage ?? 'No categories found.'),
                  OutlinedButton(
                    onPressed: viewModel.loadCategories,
                    child: const Text('Try again'),
                  ),
                ] else
                  DropdownButtonFormField<TriviaCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    isExpanded: true,
                    items: viewModel.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _category = value;
                      });
                    },
                    validator: (value) =>
                        InputValidators.validateSelection(value?.name),
                  ),
                DropdownButtonFormField<String>(
                  initialValue: _difficulty,
                  decoration: const InputDecoration(labelText: 'Difficulty'),
                  isExpanded: true,
                  items: SampleGameOptions.difficulties.map((difficulty) {
                    return DropdownMenuItem(
                      value: difficulty,
                      child: Text(difficulty),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _difficulty = value;
                    });
                  },
                  validator: InputValidators.validateSelection,
                ),
                TextFormField(
                  controller: _questionCountController,
                  decoration: const InputDecoration(
                    labelText: 'Number of questions',
                  ),
                  keyboardType: TextInputType.number,
                  validator: InputValidators.validateQuestionCount,
                ),
                if (widget.mode == GameMode.passAndPlay)
                  PlayerNamesEditor(
                    playerCount: _playerCount,
                    controllers: _playerControllers,
                    onPlayerCountChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _playerCount = value;
                        });
                      }
                    },
                  ),
                ElevatedButton(
                  onPressed:
                      viewModel.categories.isEmpty || viewModel.isStarting
                      ? null
                      : _startGame,
                  child: Text(
                    viewModel.isStarting ? 'Loading questions…' : 'Start game',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
