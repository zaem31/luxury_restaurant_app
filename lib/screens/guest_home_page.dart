import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/menu_package.dart';

class GuestHomePage extends StatelessWidget {
  const GuestHomePage({super.key});

  List<MenuPackage> _samplePackages() {
    return const [
      MenuPackage(
        id: 1,
        name: 'Royal Dinner Set',
        shortDescription: 'Premium 5-course luxury dining.',
        longDescription:
        'A premium 5-course dining experience curated by our executive chef, '
            'perfect for anniversaries, corporate events, and exclusive gatherings.',
        pricePerGuest: 120,
        imagePath: 'assets/images/royal_dinner.jpg',
      ),
      MenuPackage(
        id: 2,
        name: 'Classic Western Set',
        shortDescription: 'Comfort 4-course Western menu.',
        longDescription:
        'A simple 4-course Western menu with classic flavours, ideal for '
            'family celebrations and casual private events.',
        pricePerGuest: 90,
        imagePath: 'assets/images/classic_western.jpg',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final packages = _samplePackages();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Luxury Restaurant'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: packages.length,
        itemBuilder: (context, index) {
          final pkg = packages[index];
          return _MenuCard(
            package: pkg,
            onTap: () {
              context.goNamed('packageDetail', extra: pkg);
            },
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.menu_book_outlined),
              TextButton(
                onPressed: () => context.goNamed('register'),
                child: const Text('Login / Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final MenuPackage package;
  final VoidCallback onTap;

  const _MenuCard({
    required this.package,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                package.imagePath,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    package.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    package.shortDescription,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'RM ${package.pricePerGuest.toStringAsFixed(0)} / guest',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B3FFF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onTap,
                      child: const Text('View details'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
