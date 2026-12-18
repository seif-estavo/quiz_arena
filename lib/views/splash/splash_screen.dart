import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../widgets/page_body.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // How long the logo and loading animation stay on screen.
  static const _shownFor = Duration(seconds: 2);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_shownFor, _continue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // A player who is still signed in goes straight to Home.
  Future<void> _continue() async {
    final signedIn = await context.read<AuthViewModel>().restoreSession();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => signedIn
            ? HomeScreen(onToggleTheme: widget.onToggleTheme)
            : LoginScreen(onToggleTheme: widget.onToggleTheme),
      ),
    );
  }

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
                // The logo grows into place.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: CircleAvatar(
                    radius: AppSpacing.of(context).heroSize,
                    child: Icon(
                      Icons.quiz,
                      size: AppSpacing.of(context).heroSize,
                    ),
                  ),
                ),
                Text('Quiz Arena', style: theme.textTheme.displaySmall),
                const Text(
                  'Test your knowledge. Challenge your friends.',
                  textAlign: TextAlign.center,
                ),
                const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
