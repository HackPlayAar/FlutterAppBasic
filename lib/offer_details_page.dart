import 'package:flutter/material.dart';

import 'favorite_service.dart';
import 'offers_api.dart';

class OfferDetailsPage extends StatefulWidget {
  const OfferDetailsPage({
    super.key,
    required this.offer,
  });

  final Offer offer;

  @override
  State<OfferDetailsPage> createState() =>
      _OfferDetailsPageState();
}

class _OfferDetailsPageState
    extends State<OfferDetailsPage> {
  final _favorites = FavoriteService();

  bool _saved = false;
  bool _loading = true;
  bool _busy = false;
  bool _loadError = false;

  static const green = Color(0xFF86FF73);
  static const background = Color(0xFFF7FAF2);

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    try {
      final saved = await _favorites.isFavorite(
        widget.offer.offerKey,
      );

      if (!mounted) return;

      setState(() {
        _saved = saved;
        _loadError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = true);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_busy || _loading || _loadError) return;

    setState(() => _busy = true);

    try {
      if (_saved) {
        await _favorites.removeFavorite(
          widget.offer.offerKey,
        );
      } else {
        await _favorites.addFavorite(
          widget.offer.offerKey,
        );
      }

      if (!mounted) return;

      setState(() => _saved = !_saved);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _saved
                ? 'Offer saved to favourites'
                : 'Offer removed from favourites',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not update favourites. Try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        title: const Text('Offer details'),
        backgroundColor: background,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(24),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.local_offer_outlined,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  offer.brand,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  offer.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(offer.category),
                avatar: const Icon(
                  Icons.category_outlined,
                ),
              ),

              if (offer.expiresOn != null)
                Chip(
                  avatar: const Icon(
                    Icons.calendar_today_outlined,
                  ),
                  label: Text(
                    'Valid through ${offer.expiresOn} UTC',
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'About this offer',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            offer.description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          if (_loadError)
            TextButton(
              onPressed: () {
                setState(() {
                  _loading = true;
                });
                _loadFavorite();
              },
              child: const Text(
                'Could not load favourite. Retry',
              ),
            ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(54),
            ),

            onPressed: _loading ||
                    _busy ||
                    _loadError
                ? null
                : _toggleFavorite,

            icon: _loading || _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    _saved
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),

            label: Text(
              _saved
                  ? 'Remove from favourites'
                  : 'Save offer',
            ),
          ),
        ),
      ),
    );
  }
}