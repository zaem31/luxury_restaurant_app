import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/menu_package.dart';

class AdminManagePackagesPage extends StatelessWidget {
  const AdminManagePackagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu Packages'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed('adminDashboard'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Menu Packages',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Updated: Using ListView.builder to show real data the model
            Expanded(
              child: ListView.builder(
                itemCount: menuPackages.length,
                itemBuilder: (context, index) {
                  final pkg = menuPackages[index];
                  return _row(
                    pkg.name,
                    'RM ${pkg.pricePerGuest.toStringAsFixed(0)} / Guest',
                    pkg.imagePath,
                  );
                },
              ),
            ),

            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add new package feature coming soon')),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New Package'),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _row(String name, String price, String imagePath) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            imagePath,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            // Error handling if image is missing
            errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.restaurant, size: 40, color: Color(0xFF4B3FFF)),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(price),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.edit, size: 20, color: Colors.grey),
            SizedBox(width: 12),
            Icon(Icons.delete, size: 20, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}