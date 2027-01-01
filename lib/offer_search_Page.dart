import 'package:flutter/material.dart';

import 'offers_api.dart';

class OfferSearchPage extends StatefulWidget {
  const OfferSearchPage({super.key});

  @override
  State<OfferSearchPage> createState() => _OfferSearchPageState();
}

class _OfferSearchPageState extends State<OfferSearchPage> {
  late Future<List<Offer>> _offers = fetchOffers();
  String _query = '';
  String? _selectedCategory;

  bool _matchesQuery(Offer offer) {
    final text = [
      offer.brand,
      offer.title,
      offer.category,
      offer.description,
    ].join(' ').toLowerCase();

    final words = _query.trim().toLowerCase().split(RegExp(r'\s+'));
    return words.every((word) => text.contains(word));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF2),
      appBar: AppBar(title: const Text('Search offers')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  labelText: 'Search offers',
                  hintText: 'Try Subway or Food',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) {
                      setState(() => _selectedCategory = null);
                    },
                  ),
                  for (final category in const ['Food', 'Transport'])
                    ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? category : null;
                        });
                      },
                    ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Offer>>(
                future: _offers,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Loading offers',
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: TextButton(
                        onPressed: () => setState(() {
                          _offers = fetchOffers();
                        }),
                        child: const Text(
                          'Could not load offers. Tap to retry.',
                        ),
                      ),
                    );
                  }

                  final offers = snapshot.data ?? const <Offer>[];
                  final selectedCategory = _selectedCategory?.toLowerCase();

                  final results = offers.where((offer) {
                    final matchesCategory =
                        selectedCategory == null ||
                        offer.category.trim().toLowerCase() == selectedCategory;

                    return matchesCategory && _matchesQuery(offer);
                  }).toList();

                  if (results.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          offers.isEmpty
                              ? 'No offers available right now.'
                              : 'No matching offers. Try another search.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final offer = results[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.local_offer_outlined),
                          title: Text(offer.title),
                          subtitle: Text(
                            [
                              offer.brand,
                              if (offer.category.isNotEmpty) offer.category,
                              offer.description,
                            ].join(' · '),
                          ),
                        ),
                      );
                    },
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
