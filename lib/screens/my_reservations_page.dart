import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyReservationsPage extends StatelessWidget {
  const MyReservationsPage({super.key});

  String _formatDate(Timestamp t) => DateFormat('dd MMM yyyy').format(t.toDate());

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reservations'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(

        // This query works instantly without need to create a manual index.
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .where('userId', isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Step 1: Get the documents
          List<QueryDocumentSnapshot> docs = snapshot.data!.docs;

          //  Step 2: Sort them in the APP code instead of the DATABASE
          docs.sort((a, b) {
            Timestamp t1 = a['createdAt'] ?? Timestamp.now();
            Timestamp t2 = b['createdAt'] ?? Timestamp.now();
            return t2.compareTo(t1); // Newest first
          });

          if (docs.isEmpty) {
            return const Center(child: Text('No reservations found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final r = docs[index].data() as Map<String, dynamic>;
              final docId = docs[index].id;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFF4B3FFF),
                        child: Icon(Icons.restaurant, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['packageName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('Date: ${_formatDate(r['eventDate'])}'),
                            Text(
                                'Status: ${r['status']}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: r['status'] == 'Confirmed' ? Colors.green : Colors.orange
                                )
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => context.pushNamed('editBooking', extra: {'id': docId, ...r}),
                      ),
                    ],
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