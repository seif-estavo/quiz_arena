import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/input_validators.dart';
import '../../theme/app_spacing.dart';
import '../../view_models/auth_view_model.dart';
import '../widgets/page_body.dart';

class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final sent = await auth.sendPasswordReset(_emailController.text);
    if (!mounted) return;
    final message = sent
        ? 'If an account uses that email, a reset link is on its way.'
        : auth.errorMessage;
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.watch<AuthViewModel>().isBusy;

    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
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
                const Text('Enter the email address you used to register.'),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: InputValidators.validateEmail,
                ),
                ElevatedButton(
                  onPressed: isBusy ? null : _submit,
                  child: Text(isBusy ? 'Please wait…' : 'Send reset email'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
