import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../auth/login_screen.dart';
import '../widgets/page_body.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: PageBody(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.of(context).small,
            ),
            child: Column(
              spacing: AppSpacing.of(context).medium,
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: AppSpacing.of(context).heroSize,
                  child: Icon(
                    Icons.quiz,
                    size: AppSpacing.of(context).heroSize,
                  ),
                ),
                Text('Quiz Arena', style: theme.textTheme.displaySmall),
                const Text(
                  'Test your knowledge. Challenge your friends.',
                  textAlign: TextAlign.center,
                ),
                const CircularProgressIndicator(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            LoginScreen(onToggleTheme: onToggleTheme),
                      ),
                    );
                  },
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
