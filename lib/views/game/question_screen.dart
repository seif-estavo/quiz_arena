import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/mock/sample_matches.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/pack_question.dart';
import '../../theme/app_spacing.dart';
import '../results/results_screen.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/answer_options_layout.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_help_button.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key, required this.setup, this.previewQuestion});

  final GameSetup setup;
  final PackQuestion? previewQuestion;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  // Sample content for the layout, not questions fetched for this setup.
  static const _answers = ['Two', 'Three', 'Four', 'Five'];
  static const _letters = ['A', 'B', 'C', 'D'];
  int? _selectedOption;
  int _remainingSeconds = 30;
  Timer? _previewTimer;

  @override
  void initState() {
    super.initState();
    // A layout-preview clock, not the final game's timing/scoring policy.
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _remainingSeconds--;
      });
      if (_remainingSeconds == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The first loaded question; playing through all of them comes next.
    final loaded = widget.setup.questions.firstOrNull;
    final answers =
        widget.previewQuestion?.options ?? loaded?.options ?? _answers;
    final questionText =
        widget.previewQuestion?.text ??
        loaded?.text ??
        'Sample question: How many sides does a triangle have?';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Question preview'),
        actions: const [VoiceHelpButton()],
      ),
      body: PageBody(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.of(context).small),
          child: Column(
            spacing: AppSpacing.of(context).medium,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${widget.setup.category} · ${widget.setup.difficulty}'),
              Text('Question 1 of ${widget.setup.questionCount}'),
              if (widget.setup.mode == GameMode.passAndPlay)
                Text('Players: ${widget.setup.playerNames.join(', ')}'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Time: $_remainingSeconds s (preview)'),
                  const Text('Score: 0'),
                ],
              ),
              Text(
                questionText,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              AnswerOptionsLayout(
                options: [
                  for (var index = 0; index < answers.length; index++)
                    AnswerOptionTile(
                      letter: _letters[index],
                      answer: answers[index],
                      isSelected: _selectedOption == index,
                      onTap: _remainingSeconds == 0
                          ? null
                          : () {
                              setState(() {
                                _selectedOption = index;
                              });
                            },
                    ),
                ],
              ),
              const Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: null,
                      child: Text('50/50'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton(onPressed: null, child: Text('Skip')),
                  ),
                ],
              ),
              if (widget.previewQuestion == null)
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            ResultsScreen(match: SampleMatches.records.first),
                      ),
                    );
                  },
                  child: const Text('Preview results'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
