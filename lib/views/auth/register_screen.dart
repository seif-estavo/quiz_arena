import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../widgets/page_body.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final created = await auth.register(
      nickname: _nicknameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (created) {
      // The sign-in screen receives this and opens Home.
      Navigator.pop(context, true);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.errorMessage!)));
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.watch<AuthViewModel>().isBusy;

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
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
                  controller: _nicknameController,
                  decoration: const InputDecoration(labelText: 'Nickname'),
                  validator: InputValidators.validateNickname,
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
                TextFormField(
                  controller: _confirmationController,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                  ),
                  obscureText: true,
                  validator: (value) =>
                      InputValidators.validatePasswordConfirmation(
                        value,
                        _passwordController.text,
                      ),
                ),
                const Text(
                  'Matches you played as a guest on this phone move to your '
                  'new account.',
                ),
                ElevatedButton(
                  onPressed: isBusy ? null : _submit,
                  child: Text(isBusy ? 'Please wait…' : 'Create account'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Already have an account? Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
