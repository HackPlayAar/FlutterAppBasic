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
  bool _savingProfile = false;

  Future<void> _editProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    var name = user.userMetadata?['full_name']?.toString() ?? '';
    var email = user.email ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  onChanged: (value) => name = value.trim(),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Enter your name' : null,
                ),
                TextFormField(
                  initialValue: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  onChanged: (value) => email = value.trim(),
                  validator: (value) => !(value ?? '').contains('@')
                      ? 'Enter a valid email'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    final emailChanged = email != user.email;
    setState(() => _savingProfile = true);
    try {
      final response = await _auth.updateUser(
        UserAttributes(
          email: emailChanged ? email : null,
          data: {'full_name': name},
        ),
        emailRedirectTo: 'com.example.myapp://login-callback',
      );
      if (!mounted) return;

      final message = emailChanged && response.user?.email != email
          ? 'Name saved. Check your inboxes to confirm the email change.'
          : 'Profile saved.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your profile. Try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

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
                leading: const Icon(Icons.edit_outlined),
                title: Text(
                  _savingProfile ? 'Saving profile…' : 'Edit profile',
                ),
                onTap: _savingProfile || _signingOut ? null : _editProfile,
              ),
            ),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: Text(_signingOut ? 'Signing out…' : 'Sign out'),
                onTap: _savingProfile || _signingOut ? null : _signOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
