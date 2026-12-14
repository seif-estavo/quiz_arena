import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/challenge_repository.dart';
import '../../data/repositories/trivia_repository.dart';
import '../../logic/game_rules.dart';
import '../../logic/input_validators.dart';
import '../../models/cloud_failure.dart';
import '../../models/trivia_category.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/setup_view_model.dart';
import '../widgets/category_field.dart';
import '../widgets/page_body.dart';

class CreateChallengeScreen extends StatelessWidget {
  const CreateChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          SetupViewModel(context.read<TriviaRepository>())..loadCategories(),
      child: const _ChallengeForm(),
    );
  }
}

class _ChallengeForm extends StatefulWidget {
  const _ChallengeForm();

  @override
  State<_ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends State<_ChallengeForm> {
  final _formKey = GlobalKey<FormState>();
  final _friendController = TextEditingController();
  final _questionCountController = TextEditingController(text: '10');
  TriviaCategory? _category;
  String? _difficulty;
  bool _isSending = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final uid = context.read<AuthViewModel>().player?.firebaseUid;
    if (uid == null || !_formKey.currentState!.validate()) return;
    final viewModel = context.read<SetupViewModel>();
    final challenges = context.read<ChallengeRepository>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSending = true);

    String? message;
    final questions = await viewModel.fetchQuestions(
      categoryId: _category!.id,
      difficulty: _difficulty!,
      count: int.parse(_questionCountController.text.trim()),
    );
    if (questions == null) {
      message = viewModel.errorMessage;
    } else {
      try {
        await challenges.send(
          fromUid: uid,
          toNickname: _friendController.text,
          category: _category!.name,
          difficulty: _difficulty!,
          questions: questions,
        );
      } on CloudFailure catch (failure) {
        message = failure.message;
      }
    }

    messenger.showSnackBar(
      SnackBar(content: Text(message ?? 'Challenge sent.')),
    );
    if (!mounted) return;
    setState(() => _isSending = false);
    if (message == null) Navigator.pop(context);
  }

  @override
  void dispose() {
    _friendController.dispose();
    _questionCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Create challenge')),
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
                TextFormField(
                  controller: _friendController,
                  decoration: const InputDecoration(
                    labelText: 'Friend’s nickname',
                  ),
                  validator: InputValidators.validateNickname,
                ),
                CategoryField(
                  value: _category,
                  onChanged: (value) => setState(() => _category = value),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _difficulty,
                  decoration: const InputDecoration(labelText: 'Difficulty'),
                  isExpanded: true,
                  items: GameRules.difficulties.map((difficulty) {
                    return DropdownMenuItem(
                      value: difficulty,
                      child: Text(difficulty),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _difficulty = value),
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
                ElevatedButton(
                  onPressed: viewModel.categories.isEmpty || _isSending
                      ? null
                      : _submit,
                  child: Text(_isSending ? 'Sending…' : 'Send challenge'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
