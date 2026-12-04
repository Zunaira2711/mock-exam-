import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../cubit/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AuthCubit>();
    if (_isSignUp) {
      cubit.signUp(_name.text, _email.text, _password.text);
    } else {
      cubit.signIn(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.lg),
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final s = state is Unauthenticated ? state : const Unauthenticated();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.travel_explore, size: 64, color: theme.colorScheme.primary),
                    const SizedBox(height: Gap.md),
                    Text('Campus Lost & Found',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: Gap.xs),
                    Text(_isSignUp ? 'Create your account' : 'Sign in to continue',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: Gap.lg),
                    if (_isSignUp) ...[
                      TextField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Name'),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: Gap.md),
                    ],
                    TextField(
                      controller: _email,
                      decoration: const InputDecoration(labelText: 'IBA email'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: Gap.md),
                    TextField(
                      controller: _password,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                    ),
                    if (s.error != null) ...[
                      const SizedBox(height: Gap.md),
                      Text(s.error!,
                          style: TextStyle(color: theme.colorScheme.error)),
                    ],
                    const SizedBox(height: Gap.lg),
                    FilledButton(
                      onPressed: s.submitting ? null : _submit,
                      child: s.submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_isSignUp ? 'Sign up' : 'Log in'),
                    ),
                    TextButton(
                      onPressed: s.submitting
                          ? null
                          : () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(_isSignUp
                          ? 'Already have an account? Log in'
                          : 'New here? Create an account'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
