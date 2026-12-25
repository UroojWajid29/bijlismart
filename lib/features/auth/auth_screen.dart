import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false, _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      _say(e.message ?? 'Sign-in failed (${e.code})');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = FirebaseAuth.instance;
    final email = _email.text.trim(), name = _name.text.trim(), register = _register;
    await _run(() async {
      if (register) {
        final result = await auth.createUserWithEmailAndPassword(email: email, password: _password.text);
        await result.user?.updateDisplayName(name);
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: _password.text);
      }
    });
  }

  Future<void> _reset() async {
    final email = _email.text.trim();
    if (!email.contains('@')) return _say('Enter your email first.');
    await _run(() async {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _say('If an account exists, a reset link is on its way.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Icon(Icons.bolt_rounded, size: 56, color: Theme.of(context).colorScheme.primary),
                Text('BijliSmart', textAlign: TextAlign.center, style: text.headlineMedium),
                const SizedBox(height: 32),
                if (_register) ...[
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) => v!.trim().isEmpty ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: (v) => v!.length < 6 ? 'At least 6 characters' : null,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Please wait…' : _register ? 'Create account' : 'Log in'),
                ),
                TextButton(
                  onPressed: _busy ? null : () => setState(() => _register = !_register),
                  child: Text(_register ? 'I already have an account' : 'Create a new account'),
                ),
                if (!_register)
                  TextButton(onPressed: _busy ? null : _reset, child: const Text('Forgot password?')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
