import 'package:flutter/material.dart';

import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';

class PackQuestionEditor extends StatelessWidget {
  const PackQuestionEditor({
    super.key,
    required this.questionNumber,
    required this.questionController,
    required this.optionControllers,
    required this.correctOption,
    required this.onCorrectOptionChanged,
    required this.onRemove,
  });

  final int questionNumber;
  final TextEditingController questionController;
  final List<TextEditingController> optionControllers;
  final int? correctOption;
  final ValueChanged<int?> onCorrectOptionChanged;
  final VoidCallback? onRemove;

  static const _letters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.of(context).medium),
        child: Column(
          spacing: AppSpacing.of(context).medium,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text('Question $questionNumber'),
              trailing: IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove question',
              ),
            ),
            TextFormField(
              controller: questionController,
              decoration: const InputDecoration(labelText: 'Question text'),
              maxLines: null,
              validator: InputValidators.validateRequiredText,
            ),
            for (var index = 0; index < 4; index++)
              TextFormField(
                controller: optionControllers[index],
                decoration: InputDecoration(
                  labelText: 'Option ${_letters[index]}',
                ),
                validator: (value) => InputValidators.validateQuestionOption(
                  value,
                  optionControllers
                      .map((controller) => controller.text)
                      .toList(),
                ),
              ),
            DropdownButtonFormField<int>(
              initialValue: correctOption,
              decoration: const InputDecoration(labelText: 'Correct option'),
              items: [0, 1, 2, 3].map((index) {
                return DropdownMenuItem(
                  value: index,
                  child: Text('Option ${_letters[index]}'),
                );
              }).toList(),
              onChanged: onCorrectOptionChanged,
              validator: InputValidators.validateCorrectOption,
            ),
          ],
        ),
      ),
    );
  }
}
