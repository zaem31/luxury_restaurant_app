import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/menu_package.dart';

class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  bool _showSearchResult = false;

  final MenuPackage royalSet = const MenuPackage(
    id: 1,
    name: 'Royal Dinner Set',
    shortDescription: 'Premium 5-course luxury dining.',
    longDescription:
    'A premium 5-course dining experience curated by our executive chef.',
    pricePerGuest: 120,
    imagePath: 'assets/images/royal_dinner.jpg',
  );

  final MenuPackage classicSet = const MenuPackage(
    id: 2,
    name: 'Classic Western Set',
    shortDescription: 'Comfort 4-course Western menu.',
    longDescription: 'A simple 4-course Western menu with classic flavours.',
    pricePerGuest: 90,
    imagePath: 'assets/images/classic_western.jpg',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'HOME',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.goNamed('guestHome'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),

      // scrollable
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome Zaim',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Find your perfect event package',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),

            //  Tap royal card -> Booking Details (Page 6)
            _packageCard(
              pkg: royalSet,
              onTap: () => context.goNamed('bookingDetails', extra: royalSet),
            ),

            const SizedBox(height: 18),

            // Search box (tap -> show result)
            TextField(
              readOnly: true,
              onTap: () => setState(() => _showSearchResult = true),
              decoration: InputDecoration(
                hintText: 'Search package',
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            if (_showSearchResult) ...[
              const SizedBox(height: 16),
              const Text(
                'Search Result',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              //  Tap classic result -> Booking Details (Page 6)
              _packageCard(
                pkg: classicSet,
                onTap: () =>
                    context.goNamed('bookingDetails', extra: classicSet),
              ),
            ],
          ],
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            Icon(Icons.restaurant_menu),
            Icon(Icons.search),
            Icon(Icons.person),
          ],
        ),
      ),
    );
  }

  Widget _packageCard({required MenuPackage pkg, required VoidCallback onTap}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pkg.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(pkg.imagePath, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'RM ${pkg.pricePerGuest.toStringAsFixed(0)} / Guest',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
