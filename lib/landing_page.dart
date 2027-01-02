import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'location_picker.dart';
import 'offers_api.dart';
import 'settings.dart';

import 'offer_search_Page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  String? _location;

  @override
  void initState() {
    super.initState();
    _loadCurrentArea();
  }

  Future<void> _loadCurrentArea() async {
    final area = await detectCurrentArea();
    if (!mounted || area == null || _location != null) return;
    setState(() => _location = area);
  }

  Future<void> _chooseLocation() async {
    final selected = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const LocationPickerPage()),
    );
    if (!mounted || selected == null) return;
    setState(() => _location = selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _GreenHeader(
                location: _location ?? 'Choose location',
                onLocationTap: _chooseLocation,
              ),
              const SizedBox(height: 24),
              const _CategoryCards(),
              const SizedBox(height: 24),
              const _HomeOffers(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _LandingFooter(onLocationTap: _chooseLocation),
    );
  }
}

class _GreenHeader extends StatelessWidget {
  const _GreenHeader({required this.location, required this.onLocationTap});

  final String location;
  final VoidCallback onLocationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.sizeOf(context).height * 0.42,
      decoration: const BoxDecoration(
        color: Color(0xFF00E600),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _GreetingRow(),
                    const SizedBox(height: 12),
                    _LocationSearchBar(
                      location: location,
                      onTap: onLocationTap,
                    ),
                    const SizedBox(height: 12),
                    _OfferBanner(
                      imageHeight: (constraints.maxHeight * 0.36).clamp(
                        90.0,
                        140.0,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good Morning',
              style: TextStyle(fontSize: 13, color: Colors.black),
            ),
            SizedBox(height: 2),
            Text(
              'Aarav Shah',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFD9FFD9),
          child: Icon(
            Icons.notifications_active,
            color: Colors.black,
            size: 22,
          ),
        ),
      ],
    );
  }
}

class _LocationSearchBar extends StatelessWidget {
  const _LocationSearchBar({required this.location, required this.onTap});

  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(28));
    return Material(
      color: const Color(0xFFD9FFD9),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.expand_more),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferBanner extends StatelessWidget {
  const _OfferBanner({required this.imageHeight});

  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flat 50% OFF on first order!',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Begin your day with positivity and energy to face anything.',
                style: TextStyle(fontSize: 11, color: Colors.black87),
              ),
              SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFD9FFD9),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Text(
                    'Order',
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Image(
            image: const AssetImage('assets/images/coffee_mug_img.png'),
            height: imageHeight,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}

class _CategoryCards extends StatelessWidget {
  const _CategoryCards();

  @override
  Widget build(BuildContext context) {
    const categories = [
      ('Food', Icons.restaurant_outlined),
      ('Transport', Icons.directions_car_outlined),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),

      child: Row(
        children: [
          for (final category in categories)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),

                child: InkWell(
                  borderRadius:
                      BorderRadius.circular(16),

                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OfferSearchPage(
                          initialCategory:
                              category.$1,
                        ),
                      ),
                    );
                  },

                  child: Container(
                    padding:
                        const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFD9FFD9,
                      ),

                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Icon(
                          category.$2,
                          size: 30,
                          color: Colors.black87,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          category.$1,

                          style:
                              const TextStyle(
                            fontSize: 17,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'View offers',
                          style: TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeOffers extends StatefulWidget {
  const _HomeOffers();

  @override
  State<_HomeOffers> createState() => _HomeOffersState();
}

class _HomeOffersState extends State<_HomeOffers> {
  late Future<List<Offer>> _offers = fetchOffers();
  String? _selectedBrand;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PopularBrands(
          onBrandTap: (brand) => setState(() => _selectedBrand = brand),
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<Offer>>(
          future: _offers,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator(
                semanticsLabel: 'Loading offers',
              );
            }
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(() => _offers = fetchOffers()),
                child: const Text('Could not load offers. Retry'),
              );
            }

            final offers = snapshot.data ?? const <Offer>[];
            final selectedBrand = _selectedBrand;
            final subwayOffer = offers
                .where((offer) => offer.brand.trim().toLowerCase() == 'subway')
                .firstOrNull;
            final brandOffers = offers.where(
              (offer) =>
                  offer.brand.trim().toLowerCase() ==
                  selectedBrand?.toLowerCase(),
            );

            return Column(
              children: [
                if (selectedBrand != null) ...[
                  Text(
                    '$selectedBrand offers',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (brandOffers.isEmpty)
                    const Text('No offers available for this brand.'),
                  for (final offer in brandOffers)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      title: Text(offer.title),
                      subtitle: Text(offer.description),
                    ),
                  const SizedBox(height: 16),
                ],
                _SubwayCard(offer: subwayOffer),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PopularBrands extends StatelessWidget {
  const _PopularBrands({required this.onBrandTap});

  final ValueChanged<String> onBrandTap;

  @override
  Widget build(BuildContext context) {
    const brands = {
      'Grab': 'assets/images/grab.png',
      'Uber': 'assets/images/uber.png',
      "McDonald's": 'assets/images/mcdonalds.png',
      'Swiggy': 'assets/images/swiggy.png',
      'Zomato': 'assets/images/zomato.png',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Brands',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              for (final brand in brands.entries)
                Expanded(
                  child: InkWell(
                    onTap: () => onBrandTap(brand.key),
                    borderRadius: BorderRadius.circular(6),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          brand.value,
                          fit: BoxFit.cover,
                          semanticLabel: '${brand.key} offers',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubwayCard extends StatelessWidget {
  const _SubwayCard({required this.offer});

  final Offer? offer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFB7E3BE),
          border: Border.all(color: const Color(0xFFB7E3BE)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Subway',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF173B24),
                    ),
                  ),
                  Text(offer?.title ?? 'No offers right now'),
                  if (offer case final current?)
                    Text(
                      current.description,
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Image.asset(
                'assets/images/subway_san.png',
                height: 80,
                alignment: Alignment.centerRight,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingFooter extends StatelessWidget {
  const _LandingFooter({required this.onLocationTap});

  final VoidCallback onLocationTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      child: NavigationBar(
        height: 60,
        backgroundColor: Color(0xFF86FF73),
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        onDestinationSelected: (index) {
          if (index == 1) {
            onLocationTap();
            return;
          }
          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OfferSearchPage()),
            );
            return;
          }
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            );
          }
        },
        destinations: [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            label: 'Location',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
