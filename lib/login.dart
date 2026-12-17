import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onGoogleSignIn});

  final Future<bool> Function() onGoogleSignIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _green = Color(0xFFB9F45A);
  static const _ink = Color(0xFF17220D);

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
        setState(() {
          _errorMessage = 'Could not open Google sign-in. Try again.';
        });
      }
    } catch (_) {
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
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to browse offers from your favorite brands.',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4D5745)),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _openingBrowser ? null : _signIn,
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