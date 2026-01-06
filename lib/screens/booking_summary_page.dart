import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart'; //  To get current user
import 'package:cloud_firestore/cloud_firestore.dart'; // To save booking

import '../models/menu_package.dart';

class BookingSummaryPage extends StatefulWidget {
  final MenuPackage package;
  final DateTime eventDate;
  final TimeOfDay eventTime;
  final int guests;
  final double total;

  const BookingSummaryPage({
    super.key,
    required this.package,
    required this.eventDate,
    required this.eventTime,
    required this.guests,
    required this.total,
  });

  @override
  State<BookingSummaryPage> createState() => _BookingSummaryPageState();
}

class _BookingSummaryPageState extends State<BookingSummaryPage> {
  bool _isLoading = false;

  String get _dateText => DateFormat('dd MMM yyyy').format(widget.eventDate);

  String get _timeText {
    final dt = DateTime(2025, 1, 1, widget.eventTime.hour, widget.eventTime.minute);
    return DateFormat('h:mm a').format(dt);
  }

  //  Function to Save to Firestore
  Future<void> _confirmBooking() async {
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }

      // Prepare data
      final newReservation = {
        'userId': user.uid,
        'email': user.email,
        'packageName': widget.package.name,
        'packageId': widget.package.id,
        'eventDate': Timestamp.fromDate(widget.eventDate),
        'eventTime': '${widget.eventTime.hour}:${widget.eventTime.minute}',
        'guests': widget.guests,
        'totalPrice': widget.total,
        'status': 'Pending', // New bookings are pending
        'createdAt': FieldValue.serverTimestamp(), // Used for ordering the list
      };

      // 1. Save to Firestore
      await FirebaseFirestore.instance.collection('reservations').add(newReservation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking Confirmed!')),
      );

      //  2. Navigate to MyReservations
      context.goNamed('myReservations');

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error booking: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Summary'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'BOOKING SUMMARY',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 20),

            _infoRow('Package', widget.package.name),
            const SizedBox(height: 10),

            _infoRow('Event Date', _dateText),
            const SizedBox(height: 10),

            _infoRow('Event Time', _timeText),
            const SizedBox(height: 10),

            _infoRow('Guests', widget.guests.toString()),
            const SizedBox(height: 10),

            _infoRow(
              'Price / Guest',
              'RM ${widget.package.pricePerGuest.toStringAsFixed(0)}',
            ),

            const SizedBox(height: 18),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 18),

            _infoRow(
              'TOTAL',
              'RM ${widget.total.toStringAsFixed(0)}',
              isTotal: true,
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _confirmBooking,
                child: const Text('Confirm Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isTotal ? const Color(0xFF4B3FFF) : Colors.black,
          ),
        ),
      ],
    );
  }
}