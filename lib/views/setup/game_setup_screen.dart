import 'package:flutter/material.dart';

import '../../data/mock/sample_game_options.dart';
import '../../logic/input_validators.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../theme/app_spacing.dart';
import '../game/question_screen.dart';
import '../game/turn_handoff_screen.dart';
import '../widgets/page_body.dart';
import '../widgets/player_names_editor.dart';
import '../widgets/voice_help_button.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key, this.mode = GameMode.solo});

  final GameMode mode;

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionCountController = TextEditingController(text: '10');
  final _playerControllers = List.generate(4, (_) => TextEditingController());
  int _playerCount = 2;
  String? _category;
  String? _difficulty;

  void _startGame() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      final setup = GameSetup(
        mode: widget.mode,
        category: _category!,
        difficulty: _difficulty!,
        questionCount: int.parse(_questionCountController.text.trim()),
        playerNames: widget.mode == GameMode.passAndPlay
            ? _playerControllers
                  .take(_playerCount)
                  .map((controller) => controller.text.trim())
                  .toList()
            : [],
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
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  isExpanded: true,
                  items: SampleGameOptions.categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _category = value;
                    });
                  },
                  validator: InputValidators.validateSelection,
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
                  onPressed: _startGame,
                  child: const Text('Start game'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
