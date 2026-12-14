import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/input_validators.dart';
import '../../models/trivia_category.dart';
import '../../view_models/setup_view_model.dart';

/// The category dropdown, with its loading and failure states.
class CategoryField extends StatelessWidget {
  const CategoryField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TriviaCategory? value;
  final ValueChanged<TriviaCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SetupViewModel>();
    if (viewModel.isLoadingCategories) return const LinearProgressIndicator();
    if (viewModel.categories.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(viewModel.errorMessage ?? 'No categories found.'),
          OutlinedButton(
            onPressed: viewModel.loadCategories,
            child: const Text('Try again'),
          ),
        ],
      );
    }
    return DropdownButtonFormField<TriviaCategory>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Category'),
      isExpanded: true,
      items: viewModel.categories.map((category) {
        return DropdownMenuItem(value: category, child: Text(category.name));
      }).toList(),
      onChanged: onChanged,
      validator: (category) =>
          InputValidators.validateSelection(category?.name),
    );
  }
}
