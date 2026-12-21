import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<String?> detectCurrentArea({bool requestPermission = false}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final places = await Geocoding()
        .placemarkFromCoordinates(position.latitude, position.longitude)
        .timeout(const Duration(seconds: 8));

    if (places.isEmpty) return null;

    final place = places.first;
    final area = [place.subLocality, place.locality, place.administrativeArea]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toSet()
        .join(', ');

    return area.isEmpty ? null : area;
  } catch (_) {
    return null;
  }
}

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final _client = Supabase.instance.client;
  late var _addresses = _loadAddresses();
  bool _busy = false;

  Future<List<Map<String, dynamic>>> _loadAddresses() async {
    return await _client
        .from('user_addresses')
        .select('label, address')
        .order('created_at', ascending: false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _busy = true);
    final area = await detectCurrentArea(requestPermission: true);
    if (!mounted) return;
    setState(() => _busy = false);

    if (area == null) {
      _showMessage(
        'Could not detect your area. Check location permissions '
        'or add an address manually.',
      );
      return;
    }

    Navigator.pop(context, area);
  }

  Future<void> _addAddress() async {
    final formKey = GlobalKey<FormState>();
    var label = '';
    var address = '';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add address'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Label, e.g. Home',
                  ),
                  maxLength: 40,
                  onChanged: (value) => label = value.trim(),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Enter a label' : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Full address'),
                  keyboardType: TextInputType.streetAddress,
                  maxLines: 3,
                  maxLength: 300,
                  onChanged: (value) => address = value.trim(),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Enter an address' : null,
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
    setState(() => _busy = true);

    try {
      await _client.from('user_addresses').insert({
        'label': label,
        'address': address,
      });

      if (!mounted) return;
      setState(() => _addresses = _loadAddresses());
      _showMessage('Address saved.');
    } catch (_) {
      if (mounted) _showMessage('Could not save the address. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose location')),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _addresses,
          builder: (context, snapshot) {
            final addresses = snapshot.data ?? const <Map<String, dynamic>>[];

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: const Text('Use current location'),
                  onTap: _busy ? null : _useCurrentLocation,
                ),
                ListTile(
                  leading: const Icon(Icons.add_location_alt_outlined),
                  title: const Text('Add address'),
                  onTap: _busy ? null : _addAddress,
                ),
                const Divider(),
                const ListTile(title: Text('Saved addresses')),
                if (_busy || snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator(),
                if (snapshot.hasError)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _addresses = _loadAddresses()),
                    child: const Text('Could not load addresses. Retry'),
                  )
                else if (snapshot.connectionState == ConnectionState.done &&
                    addresses.isEmpty)
                  const ListTile(title: Text('No saved addresses yet')),
                for (final row in addresses)
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(row['label'] as String),
                    subtitle: Text(row['address'] as String),
                    onTap: _busy
                        ? null
                        : () =>
                              Navigator.pop(context, row['address'] as String),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
