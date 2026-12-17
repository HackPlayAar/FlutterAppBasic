import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _auth = Supabase.instance.client.auth;
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);

    try {
      await _auth.signOut();
      if (!mounted) return;

      Navigator.of(context).pop();
    } on AuthException {
      if (!mounted) return;

      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final fullName = user?.userMetadata?['full_name'];
    final displayName = fullName is String && fullName.trim().isNotEmpty
        ? fullName.trim()
        : 'My account';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF2),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFFF7FAF2),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFD9FFD9),
                  foregroundColor: Color(0xFF17220D),
                  child: Icon(Icons.person_outline),
                ),
                title: Text(displayName),
                subtitle: user?.email == null ? null : Text(user!.email!),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: Text(_signingOut ? 'Signing out…' : 'Sign out'),
                enabled: !_signingOut,
                onTap: _signingOut ? null : _signOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}