import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminManageReservationsPage extends StatefulWidget {
  const AdminManageReservationsPage({super.key});

  @override
  State<AdminManageReservationsPage> createState() =>
      _AdminManageReservationsPageState();
}

class _AdminManageReservationsPageState extends State<AdminManageReservationsPage> {


  Color _getStatusColor(String status) {
    switch (status) {
      case 'Confirmed': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return Colors.orange; // Pending
    }
  }

  Future<void> _editReservation(String docId, Map<String, dynamic> current) async {
    final timeCtrl = TextEditingController(text: current['eventTime'] as String);
    final guestsCtrl = TextEditingController(text: (current['guests']).toString());
    String statusValue = current['status'] as String;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Update Reservation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(labelText: 'Time', hintText: 'e.g. 8:00 PM')
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: guestsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Guests')
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: statusValue,
                  items: const [
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Confirmed', child: Text('Confirmed')),
                    DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                  ],
                  onChanged: (v) { if (v != null) statusValue = v; },
                  decoration: const InputDecoration(labelText: 'Update Status', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3FFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
              ),
              onPressed: () async {
                await FirebaseFirestore.instance.collection('reservations').doc(docId).update({
                  'eventTime': timeCtrl.text.trim(),
                  'guests': int.tryParse(guestsCtrl.text.trim()) ?? current['guests'],
                  'status': statusValue,
                });
                Navigator.pop(context, true);
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reservation updated successfully!'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Reservations'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed('adminDashboard'),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('No reservations found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final r = docs[index].data() as Map<String, dynamic>;
              final docId = docs[index].id;
              final status = r['status'] ?? 'Pending';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  title: Text(
                    r['packageName'] ?? 'Package',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Customer: ${r['email']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('Time: ${r['eventTime']} | Guests: ${r['guests']}'),
                        const SizedBox(height: 8),
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                                color: _getStatusColor(status),
                                fontWeight: FontWeight.bold,
                                fontSize: 12
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_note, color: Color(0xFF4B3FFF), size: 30),
                    onPressed: () => _editReservation(docId, r),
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