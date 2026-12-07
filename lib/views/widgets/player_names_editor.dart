import 'package:flutter/material.dart';

import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';

class PlayerNamesEditor extends StatelessWidget {
  const PlayerNamesEditor({
    super.key,
    required this.playerCount,
    required this.controllers,
    required this.onPlayerCountChanged,
  });

  final int playerCount;
  final List<TextEditingController> controllers;
  final ValueChanged<int?> onPlayerCountChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.of(context).medium,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          initialValue: playerCount,
          decoration: const InputDecoration(labelText: 'Number of players'),
          items: [2, 3, 4].map((count) {
            return DropdownMenuItem(
              value: count,
              child: Text('$count players'),
            );
          }).toList(),
          onChanged: onPlayerCountChanged,
        ),
        for (var index = 0; index < playerCount; index++)
          TextFormField(
            controller: controllers[index],
            decoration: InputDecoration(labelText: 'Player ${index + 1} name'),
            validator: (value) => InputValidators.validatePlayerName(
              value,
              controllers
                  .take(playerCount)
                  .map((controller) => controller.text)
                  .toList(),
            ),
          ),
      ],
    );
  }
}
