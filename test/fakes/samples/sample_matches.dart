import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/match_answer.dart';
import 'package:quiz_arena/models/match_record.dart';

class SampleMatches {
  // Layout fixtures only. These are not completed or saved player games.
  static final records = List<MatchRecord>.unmodifiable([
    MatchRecord(
      id: 'sample-general',
      category: 'General Knowledge',
      difficulty: 'Easy',
      mode: GameMode.solo,
      completedAt: DateTime(2026, 12, 3),
      score: 100,
      answers: const [
        MatchAnswer(
          question: 'How many sides does a triangle have?',
          chosenAnswer: 'Three',
          correctAnswer: 'Three',
          timeTakenSeconds: 6,
        ),
        MatchAnswer(
          question: 'Which planet is known as the Red Planet?',
          chosenAnswer: 'Venus',
          correctAnswer: 'Mars',
          timeTakenSeconds: 9,
        ),
        MatchAnswer(
          question: 'What is the largest ocean on Earth?',
          chosenAnswer: null,
          correctAnswer: 'Pacific Ocean',
          timeTakenSeconds: 30,
        ),
      ],
    ),
    MatchRecord(
      id: 'sample-science',
      category: 'Science',
      difficulty: 'Medium',
      mode: GameMode.solo,
      completedAt: DateTime(2026, 12, 2),
      score: 200,
      answers: const [
        MatchAnswer(
          question: 'Which planet is known as the Red Planet?',
          chosenAnswer: 'Mars',
          correctAnswer: 'Mars',
          timeTakenSeconds: 5,
        ),
        MatchAnswer(
          question: 'What is the chemical symbol for oxygen?',
          chosenAnswer: 'O',
          correctAnswer: 'O',
          timeTakenSeconds: 8,
        ),
      ],
    ),
  ]);
}
