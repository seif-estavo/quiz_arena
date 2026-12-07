import 'package:flutter/material.dart';

import '../../data/mock/sample_matches.dart';
import '../../models/game_mode.dart';
import '../../models/game_setup.dart';
import '../results/results_screen.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/answer_options_layout.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key, required this.setup});

  final GameSetup setup;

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
                'Sample question: How many sides does a triangle have?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              AnswerOptionsLayout(
                options: [
                  for (var index = 0; index < _answers.length; index++)
                    AnswerOptionTile(
                      letter: _letters[index],
                      answer: _answers[index],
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
