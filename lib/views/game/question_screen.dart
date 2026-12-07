import 'package:flutter/material.dart';

import '../../data/mock/sample_matches.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../../models/pack_question.dart';
import '../results/results_screen.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/answer_options_layout.dart';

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

  @override
  Widget build(BuildContext context) {
    final answers = widget.previewQuestion?.options ?? _answers;
    final questionText =
        widget.previewQuestion?.text ??
        'Sample question: How many sides does a triangle have?';

    return Scaffold(
      appBar: AppBar(title: const Text('Question preview')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${widget.setup.category} · ${widget.setup.difficulty}'),
              Text('Question 1 of ${widget.setup.questionCount}'),
              if (widget.setup.mode == GameMode.passAndPlay)
                Text('Players: ${widget.setup.playerNames.join(', ')}'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text('Time: 30 s (preview)'), Text('Score: 0')],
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
                      onTap: () {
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
