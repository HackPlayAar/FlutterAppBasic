import 'package:flutter/material.dart';
import 'settings.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _GreenHeader(),
              SizedBox(height: 24),
              _CategoryCards(),
              SizedBox(height: 24),
              _PopluarBrands(),
              SizedBox(height: 20),
              _SubwayCard(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _LandingFooter(),
    );
  }
}

class _GreenHeader extends StatelessWidget {
  const _GreenHeader();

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
                    const _LocationSearchBar(),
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
  const _LocationSearchBar();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFD9FFD9),
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.search, size: 20, color: Colors.black87),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Mumbai',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ),
            CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFEFFFEF),
              child: Icon(Icons.location_on, size: 20, color: Colors.black),
            ),
          ],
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
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _CategoryCard(
                title: 'Food',
                time: 'In 30 min',
                imagePath: 'assets/images/food.png',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _CategoryCard(
                title: 'Market',
                time: 'In 35 min',
                imagePath: 'assets/images/market.png',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _CategoryCard(
                title: 'Delivery',
                time: 'In 1 hour',
                imagePath: 'assets/images/delivery.png',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.time,
    required this.imagePath,
  });

  final String title;
  final String time;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFD9FFD9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          Text(
            time,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Image.asset(
                imagePath,
                width: 70,
                height: 60,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopluarBrands extends StatelessWidget {
  const _PopluarBrands();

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
            'Popular Brand',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              for (final brand in brands.entries)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        brand.value,
                        fit: BoxFit.cover,
                        semanticLabel: brand.key,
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
  const _SubwayCard();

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
            const Expanded(
              flex: 2,
              child: Text(
                'Subway',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF173B24),
                ),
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
  const _LandingFooter();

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
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>      (
          builder: (_) => const SettingsPage(),
              ),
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
