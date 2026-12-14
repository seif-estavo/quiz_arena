import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../home/home_screen.dart';
import '../widgets/page_body.dart';
import 'recovery_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final signedIn = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    _finish(auth, signedIn);
  }

  Future<void> _continueAsGuest() async {
    final auth = context.read<AuthViewModel>();
    _finish(auth, await auth.continueAsGuest());
  }

  Future<void> _openRegistration() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (context) => const RegisterScreen()),
    );
    if (created == true && mounted) _openHome();
  }

  void _finish(AuthViewModel auth, bool succeeded) {
    if (!mounted) return;
    if (succeeded) {
      _openHome();
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.errorMessage!)));
    }
  }

  // Removes the sign-in screens, so Back cannot return to them.
  void _openHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (context) => HomeScreen(onToggleTheme: widget.onToggleTheme),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.watch<AuthViewModel>().isBusy;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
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
                Text(
                  'Welcome back to Quiz Arena',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: InputValidators.validateEmail,
                ),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: InputValidators.validatePassword,
                ),
                ElevatedButton(
                  onPressed: isBusy ? null : _submit,
                  child: Text(isBusy ? 'Please wait…' : 'Sign in'),
                ),
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) => const RecoveryScreen(),
                            ),
                          );
                        },
                  child: const Text('Forgot password?'),
                ),
                TextButton(
                  onPressed: isBusy ? null : _openRegistration,
                  child: const Text('Create an account'),
                ),
                TextButton(
                  onPressed: isBusy ? null : _continueAsGuest,
                  child: const Text('Continue as guest'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
