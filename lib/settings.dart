import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const _background = Color(0xFFF7FAF2);
  static const _maxPhotoBytes = 5 * 1024 * 1024;
  static const _photoTypes = {'image/jpeg', 'image/png', 'image/webp'};

  final _auth = Supabase.instance.client.auth;
  final _avatars = Supabase.instance.client.storage.from('avatars');
  final _picker = ImagePicker();

  Uint8List? _avatarBytes;
  bool _uploadingAvatar = false;
  bool _savingProfile = false;
  bool _signingOut = false;

  bool get _busy => _uploadingAvatar || _savingProfile || _signingOut;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadAvatar() async {
    final userId = _auth.currentUser?.id;
    if (userId == null) return;

    try {
      final bytes = await _avatars.download('$userId/avatar');
      if (!mounted ||
          _auth.currentUser?.id != userId ||
          _avatarBytes != null) {
        return;
      }

      setState(() => _avatarBytes = bytes);
    } catch (_) {
      // Show the default icon if the photo is missing or cannot be loaded.
    }
  }

  Future<void> _changeProfilePhoto() async {
    final userId = _auth.currentUser?.id;
    if (userId == null || _busy) return;

    setState(() => _uploadingAvatar = true);

    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (photo == null || !mounted || _auth.currentUser?.id != userId) {
        return;
      }

      if (await photo.length() > _maxPhotoBytes) {
        if (mounted) _showMessage('Choose a photo no larger than 5 MB.');
        return;
      }

      final bytes = await photo.readAsBytes();
      if (!mounted || _auth.currentUser?.id != userId) return;

      final contentType = lookupMimeType('', headerBytes: bytes);
      if (contentType == null || !_photoTypes.contains(contentType)) {
        _showMessage('Choose a JPEG, PNG, or WebP photo.');
        return;
      }

      await _avatars.uploadBinary(
        '$userId/avatar',
        bytes,
        fileOptions: FileOptions(
          contentType: contentType,
          cacheControl: '0',
          upsert: true,
        ),
      );

      if (!mounted || _auth.currentUser?.id != userId) return;
      setState(() => _avatarBytes = bytes);
      _showMessage('Profile photo updated.');
    } catch (_) {
      if (mounted) _showMessage('Could not upload the photo. Try again.');
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _editProfile() async {
    final user = _auth.currentUser;
    if (user == null || _busy) return;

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
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: email,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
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

    if (!mounted || confirmed != true || _auth.currentUser?.id != user.id) {
      return;
    }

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
      _showMessage(
        emailChanged && response.user?.email != email
            ? 'Name saved. Check your inboxes to confirm the email change.'
            : 'Profile saved.',
      );
    } on AuthException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Could not save your profile. Try again.');
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _signingOut = true);

    try {
      await _auth.signOut();
      if (!mounted) return;

      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) _showMessage('Could not sign out. Please try again.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final name = user?.userMetadata?['full_name'];
    final displayName =
        name is String && name.trim().isNotEmpty ? name.trim() : 'My account';
    final email = user?.email;
    final photo = user == null ? null : _avatarBytes;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: _background,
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
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFD9FFD9),
                  foregroundColor: const Color(0xFF17220D),
                  foregroundImage: photo == null ? null : MemoryImage(photo),
                  child: const Icon(Icons.person_outline),
                ),
                title: Text(displayName),
                subtitle: email == null ? null : Text(email),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(
                  _uploadingAvatar ? 'Uploading photo…' : 'Change profile photo',
                ),
                onTap: _busy || user == null ? null : _changeProfilePhoto,
              ),
            ),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(_savingProfile ? 'Saving profile…' : 'Edit profile'),
                onTap: _busy || user == null ? null : _editProfile,
              ),
            ),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: Text(_signingOut ? 'Signing out…' : 'Sign out'),
                onTap: _busy || user == null ? null : _signOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}