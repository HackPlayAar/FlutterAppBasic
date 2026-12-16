import 'package:flutter/material.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: Column(children: [_GreenHeader()])),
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
