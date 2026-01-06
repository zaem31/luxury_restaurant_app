import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello, Admin',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Manage restaurant system',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 20),
            _card(
              title: 'Manage Menu Packages',
              subtitle: 'Add, edit or delete packages',
              icon: Icons.restaurant_menu,
              onTap: () => context.goNamed('adminManagePackages'),
            ),
            const SizedBox(height: 12),
            _card(
              title: 'Manage Users',
              subtitle: 'View user list',
              icon: Icons.people,
              onTap: () => context.goNamed('adminManageUsers'),
            ),
            const SizedBox(height: 12),
            _card(
              title: 'Manage Reservations',
              subtitle: 'View & update reservations',
              icon: Icons.event_note,
              onTap: () => context.goNamed('adminManageReservations'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const Icon(Icons.dashboard, color: Color(0xFF4B3FFF)), // Highlighted active
            IconButton(
              onPressed: () async {
                //  Real Logout Logic
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  context.goNamed('login');
                }
              },
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
            ),
          ],
        ),
      ),
    );
  }


  Widget _card({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFF4B3FFF)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}