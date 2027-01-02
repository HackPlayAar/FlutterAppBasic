import 'package:flutter/material.dart';

import 'favorite_service.dart';
import 'offer_details_page.dart';
import 'offers_api.dart';

class OfferSearchPage extends StatefulWidget {
  const OfferSearchPage({
    super.key,
    this.initialCategory,
    this.favoritesOnly = false,
  });

  final String? initialCategory;
  final bool favoritesOnly;

  @override
  State<OfferSearchPage> createState() =>
      _OfferSearchPageState();
}

class _OfferSearchPageState
    extends State<OfferSearchPage> {
  final _favorites = FavoriteService();

  late Future<List<Offer>> _offers;
  String _query = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();

    _selectedCategory = widget.initialCategory;
    _offers = _loadOffers();
  }

  Future<List<Offer>> _loadOffers() async {
    final offers = await fetchOffers();

    if (!widget.favoritesOnly) {
      return offers;
    }

    final keys = await _favorites.getFavoriteKeys();

    return offers
        .where(
          (offer) => keys.contains(offer.offerKey),
        )
        .toList();
  }

  Future<void> _refresh() async {
    final future = _loadOffers();

    setState(() {
      _offers = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  bool _matchesQuery(Offer offer) {
    final text = [
      offer.brand,
      offer.title,
      offer.category,
      offer.description,
    ].join(' ').toLowerCase();

    final words = _query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'));

    return words.every(
      (word) => text.contains(word),
    );
  }

  Future<void> _openOffer(Offer offer) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfferDetailsPage(
          offer: offer,
        ),
      ),
    );

    if (mounted && widget.favoritesOnly) {
      await _refresh();
    }
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const OfferSearchPage(
          favoritesOnly: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF2),

      appBar: AppBar(
        title: Text(
          widget.favoritesOnly
              ? 'Favourite offers'
              : 'Search offers',
        ),

        actions: [
          if (!widget.favoritesOnly)
            IconButton(
              tooltip: 'Favourites',
              onPressed: _openFavorites,
              icon: const Icon(
                Icons.favorite_border,
              ),
            ),
        ],
      ),

      body: SafeArea(
        top: false,

        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),

              child: TextField(
                onChanged: (value) {
                  setState(() => _query = value);
                },

                decoration: const InputDecoration(
                  hintText: 'Search brands or offers',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Wrap(
                spacing: 8,
                runSpacing: 8,

                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected:
                        _selectedCategory == null,

                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = null;
                      });
                    },
                  ),

                  for (final category in const [
                    'Food',
                    'Transport',
                  ])
                    ChoiceChip(
                      label: Text(category),

                      selected:
                          _selectedCategory ==
                          category,

                      onSelected: (_) {
                        setState(() {
                          _selectedCategory =
                              category;
                        });
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<Offer>>(
                future: _offers,

                builder: (context, snapshot) {
                  if (!snapshot.hasData &&
                      snapshot.connectionState !=
                          ConnectionState.done) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: FilledButton(
                        onPressed: _refresh,
                        child: const Text('Retry'),
                      ),
                    );
                  }

                  final offers =
                      snapshot.data ?? const <Offer>[];

                  final results = offers.where(
                    (offer) {
                      final matchesCategory =
                          _selectedCategory == null ||
                          offer.category.toLowerCase() ==
                              _selectedCategory!
                                  .toLowerCase();

                      return matchesCategory &&
                          _matchesQuery(offer);
                    },
                  ).toList();

                  return RefreshIndicator(
                    onRefresh: _refresh,

                    child: ListView.builder(
                      physics:
                          const AlwaysScrollableScrollPhysics(),

                      padding:
                          const EdgeInsets.all(16),

                      itemCount: results.isEmpty
                          ? 1
                          : results.length,

                      itemBuilder: (context, index) {
                        if (results.isEmpty) {
                          return Padding(
                            padding:
                                const EdgeInsets.all(
                              32,
                            ),

                            child: Center(
                              child: Text(
                                widget.favoritesOnly
                                    ? 'No matching saved offers.'
                                    : 'No matching offers.',
                              ),
                            ),
                          );
                        }

                        final offer = results[index];

                        return Card(
                          margin:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.all(
                              14,
                            ),

                            leading:
                                const CircleAvatar(
                              backgroundColor:
                                  Color(0xFF86FF73),

                              child: Icon(
                                Icons
                                    .local_offer_outlined,
                                color: Colors.black,
                              ),
                            ),

                            title: Text(
                              offer.brand,
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            subtitle: Text(
                              '${offer.title}\n'
                              '${offer.category}',
                            ),

                            isThreeLine: true,

                            trailing: const Icon(
                              Icons.chevron_right,
                            ),

                            onTap: () =>
                                _openOffer(offer),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}