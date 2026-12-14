import 'package:quiz_arena/models/pack_question.dart';
import 'package:quiz_arena/models/question_pack.dart';

class SamplePacks {
  // Layout fixtures, not saved or downloaded player packs.
  static final records = List<QuestionPack>.unmodifiable([
    QuestionPack(
      id: 'sample-general-pack',
      title: 'General knowledge warm-up',
      authorNickname: 'QuizFan',
      questionCount: 5,
      isOwned: true,
      isShared: false,
      questions: [
        PackQuestion(
          text: 'How many sides does a triangle have?',
          options: ['Two', 'Three', 'Four', 'Five'],
          correctOption: 1,
        ),
        PackQuestion(
          text: 'What is the largest ocean on Earth?',
          options: ['Atlantic', 'Indian', 'Pacific', 'Arctic'],
          correctOption: 2,
        ),
        PackQuestion(
          text: 'How many days are in a week?',
          options: ['Five', 'Six', 'Seven', 'Eight'],
          correctOption: 2,
        ),
        PackQuestion(
          text: 'What is the capital of France?',
          options: ['Paris', 'Rome', 'Madrid', 'Berlin'],
          correctOption: 0,
        ),
        PackQuestion(
          text: 'How many minutes are in an hour?',
          options: ['Thirty', 'Forty', 'Fifty', 'Sixty'],
          correctOption: 3,
        ),
      ],
    ),
    QuestionPack(
      id: 'sample-science-pack',
      title: 'Science basics',
      authorNickname: 'QuizFan',
      questionCount: 5,
      isOwned: true,
      isShared: true,
      questions: [
        PackQuestion(
          text: 'Which planet is known as the Red Planet?',
          options: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
          correctOption: 1,
        ),
        PackQuestion(
          text: 'What is the chemical symbol for oxygen?',
          options: ['O', 'Au', 'Fe', 'Na'],
          correctOption: 0,
        ),
        PackQuestion(
          text: 'At what Celsius temperature does pure water freeze at standard pressure?',
          options: ['Zero', 'Ten', 'Fifty', 'One hundred'],
          correctOption: 0,
        ),
        PackQuestion(
          text: 'Which organ pumps blood through the body?',
          options: ['Lungs', 'Brain', 'Heart', 'Stomach'],
          correctOption: 2,
        ),
        PackQuestion(
          text: 'What is the process by which plants use light to make food?',
          options: [
            'Digestion',
            'Photosynthesis',
            'Evaporation',
            'Condensation',
          ],
          correctOption: 1,
        ),
      ],
    ),
    QuestionPack(
      id: 'sample-sports-pack',
      title: 'Sports mix',
      authorNickname: 'Mona',
      questionCount: 10,
      isOwned: false,
      isShared: true,
    ),
  ]);
}
