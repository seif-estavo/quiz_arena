import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../../view_models/progress_view_model.dart';

class StreakTile extends StatefulWidget {
  const StreakTile({super.key});

  @override
  State<StreakTile> createState() => _StreakTileState();
}

class _StreakTileState extends State<StreakTile> {
  @override
  void initState() {
    super.initState();
    final playerId = context.read<AuthViewModel>().player?.id;
    final progress = context.read<ProgressViewModel>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => progress.load(playerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final streak = context.watch<ProgressViewModel>().streak;
    return ListTile(
      leading: const Icon(Icons.local_fire_department),
      title: const Text('Current streak'),
      subtitle: Text(streak == 1 ? '1 day' : '$streak days'),
    );
  }
}
