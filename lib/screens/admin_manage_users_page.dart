import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

class AdminManageUsersPage extends StatelessWidget {
  const AdminManageUsersPage({super.key});

  // Function to show Edit Dialog and update Firestore
  void _editUser(BuildContext context, String docId, Map<String, dynamic> userData) {
    final nameCtrl = TextEditingController(text: userData['name']);
    String roleValue = userData['role'] ?? 'User';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Text('Edit User Info'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: roleValue,
                    decoration: const InputDecoration(labelText: 'System Role', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'User', child: Text('User')),
                      DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => roleValue = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4B3FFF),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    //  Update Firestore
                    await FirebaseFirestore.instance.collection('users').doc(docId).update({
                      'name': nameCtrl.text.trim(),
                      'role': roleValue,
                    });
                    if (context.mounted) Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User updated successfully!')),
                    );
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed('adminDashboard'),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final userDocs = snapshot.data!.docs;

          if (userDocs.isEmpty) {
            return const Center(child: Text('No registered users found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: userDocs.length,
            itemBuilder: (context, index) {
              final userData = userDocs[index].data() as Map<String, dynamic>;
              final docId = userDocs[index].id;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF4B3FFF),
                    child: Text(
                      userData['name']?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    userData['name'] ?? 'No Name',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(userData['email'] ?? 'No Email'),

                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFF4B3FFF)),
                    onPressed: () => _editUser(context, docId, userData),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}