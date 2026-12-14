import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/pack_repository.dart';
import '../../models/question_pack.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/packs_view_model.dart';
import '../widgets/page_body.dart';
import '../widgets/voice_command_button.dart';
import 'pack_details_screen.dart';
import 'pack_editor_screen.dart';

class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playerId = context.read<AuthViewModel>().player?.id ?? '';
    return ChangeNotifierProvider(
      create: (context) =>
          PacksViewModel(context.read<PackRepository>(), playerId)
            ..show(mine: true),
      child: const _Packs(),
    );
  }
}

class _Packs extends StatelessWidget {
  const _Packs();

  /// Opens a screen and reloads, since it may have changed the packs.
  Future<void> _open(BuildContext context, Widget screen) async {
    final viewModel = context.read<PacksViewModel>();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => screen),
    );
    await viewModel.reload();
  }

  Future<void> _download(BuildContext context, QuestionPack pack) async {
    final messenger = ScaffoldMessenger.of(context);
    await context.read<PacksViewModel>().download(pack);
    messenger.showSnackBar(
      const SnackBar(content: Text('Saved. It can be played offline.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PacksViewModel>();
    final isGuest = context.watch<AuthViewModel>().player?.isGuest ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Question packs'),
        actions: [
          const VoiceCommandButton(),
          IconButton(
            onPressed: () => _open(context, const PackEditorScreen()),
            icon: const Icon(Icons.add),
            tooltip: 'Create pack',
          ),
        ],
      ),
      body: PageBody(
        child: Column(
          spacing: AppSpacing.of(context).medium,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => viewModel.show(mine: true),
                    child: const Text('My packs'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => viewModel.show(mine: false),
                    child: const Text('Community'),
                  ),
                ),
              ],
            ),
            Text(
              viewModel.showMine ? 'On this phone' : 'Shared by players',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Expanded(child: _list(context, viewModel, isGuest)),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, PacksViewModel viewModel, bool isGuest) {
    if (!viewModel.showMine && isGuest) {
      return const Center(child: Text('Sign in to see shared packs.'));
    }
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(child: Text(viewModel.errorMessage!));
    }
    if (viewModel.packs.isEmpty) {
      return const Center(child: Text('No packs yet.'));
    }
    return ListView.builder(
      itemCount: viewModel.packs.length,
      itemBuilder: (context, index) {
        final pack = viewModel.packs[index];
        return Card(
          child: ListTile(
            leading: Icon(pack.isShared ? Icons.public : Icons.lock_outline),
            title: Text(pack.title),
            subtitle: Text(
              'By ${pack.authorNickname}\n'
              '${pack.questionCount} questions · '
              '${pack.isShared ? 'Shared' : 'Private'}',
            ),
            onTap: () => _open(context, PackDetailsScreen(pack: pack)),
            trailing: viewModel.showMine
                ? null
                : IconButton(
                    onPressed: () => _download(context, pack),
                    icon: const Icon(Icons.download),
                    tooltip: 'Download pack',
                  ),
          ),
        );
      },
    );
  }
}
