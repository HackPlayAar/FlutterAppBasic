import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onGoogleSignIn});

  final Future<bool> Function() onGoogleSignIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _green = Color(0xFFB9F45A);
  static const _ink = Color(0xFF17220D);

  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _creatingAccount = false;
  bool _submittingEmail = false;
  String? _emailMessage;

  Future<void> _submitEmail() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (!email.contains('@') ||
        password.isEmpty ||
        (_creatingAccount && password.length < 8)) {
      setState(() {
        _emailMessage = _creatingAccount
            ? 'Enter a valid email and at least 8 password characters.'
            : 'Enter your email and password.';
      });
      return;
    }

    final auth = Supabase.instance.client.auth;

    setState(() {
      _submittingEmail = true;
      _emailMessage = null;
    });

    try {
      if (_creatingAccount) {
        final response = await auth.signUp(
          email: email,
          password: password,
          emailRedirectTo: 'com.example.myapp://login-callback',
        );

        if (mounted && response.session == null) {
          setState(() {
            _creatingAccount = false;
            _password.clear();
            _emailMessage =
                'Check your inbox for a confirmation link if registration '
                'is available. If you already have an account, sign in.';
          });
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _emailMessage = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _emailMessage = 'Could not connect. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _submittingEmail = false);
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _openingBrowser = false;
  String? _errorMessage;

  Future<void> _signIn() async {
    setState(() {
      _openingBrowser = true;
      _errorMessage = null;
    });

    try {
      final opened = await widget.onGoogleSignIn();
      if (!mounted) return;

      if (!opened) {
        if (kDebugMode) {
          debugPrint('Google sign-in: browser launch returned false');
        }
        setState(() {
          _errorMessage = 'Could not open Google sign-in. Try again.';
        });
      }
    } catch (error) {
      if (kDebugMode) {
        final reason = switch (error) {
          PlatformException(:final code) => code,
          AuthException(:final code) => code ?? 'AuthException',
          _ => error.runtimeType.toString(),
        };
        debugPrint('Google sign-in: $reason');
      }
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Could not start Google sign-in. Try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _openingBrowser = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF2),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: _green,
                      foregroundColor: _ink,
                      child: Icon(Icons.local_offer_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome',
                    style: Theme.of(context).textTheme.headlineLarge
                        ?.copyWith(color: _ink, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to browse offers from your favorite brands.',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4D5745)),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submittingEmail || _openingBrowser
                        ? null
                        : _submitEmail,
                    child: Text(
                      _submittingEmail
                          ? 'Please Wait...'
                          : (_creatingAccount ? 'Sign Up' : 'Sign In'),
                    ),
                  ),
                  TextButton(
                    onPressed: _submittingEmail || _openingBrowser
                        ? null
                        : () => setState(() {
                            _creatingAccount = !_creatingAccount;
                            _emailMessage = null;
                          }),
                    child: Text(
                      _creatingAccount
                          ? 'Already have an account? Sign in'
                          : 'New here? Create an account',
                    ),
                  ),
                  if (_emailMessage != null) Text(_emailMessage!),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _openingBrowser || _submittingEmail
                        ? null
                        : _signIn,
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: _ink,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _openingBrowser
                        ? const Text('Opening Google…')
                        : const Text('Continue with Google'),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
