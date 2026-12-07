import 'package:flutter/material.dart';

import '../../data/mock/sample_game_options.dart';
import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';
import '../widgets/page_body.dart';

class CreateChallengeScreen extends StatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _friendController = TextEditingController();
  final _questionCountController = TextEditingController(text: '10');
  String? _category;
  String? _difficulty;

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Challenge sending is not available yet.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _friendController.dispose();
    _questionCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Send challenge'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
