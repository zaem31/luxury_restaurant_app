import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/menu_package.dart';

class BookingDetailsPage extends StatefulWidget {
  final MenuPackage package;

  const BookingDetailsPage({super.key, required this.package});

  @override
  State<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
  DateTime? _eventDate;
  TimeOfDay? _eventTime;

  int _guests = 10;
  final double _serviceCharge = 0;

  double get _total {
    return (widget.package.pricePerGuest * _guests) + _serviceCharge;
  }

  String get _dateText {
    if (_eventDate == null) return '';
    return DateFormat('dd MMM yyyy').format(_eventDate!);
  }

  String get _timeText {
    if (_eventTime == null) return '';
    final dt = DateTime(2025, 1, 1, _eventTime!.hour, _eventTime!.minute);
    return DateFormat('h:mm a').format(dt);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _eventDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (picked != null) {
      setState(() => _eventTime = picked);
    }
  }

  void _continue() {
    if (_eventDate == null || _eventTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select event date and time.')),
      );
      return;
    }

    //  Go to Booking Summary and pass details
    context.goNamed(
      'bookingSummary',
      extra: {
        'package': widget.package,
        'eventDate': _eventDate!,
        'eventTime': _eventTime!,
        'guests': _guests,
        'total': _total,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Details for "${pkg.name}"'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Event Date'),
            const SizedBox(height: 6),
            TextField(
              readOnly: true,
              onTap: _pickDate,
              decoration: InputDecoration(
                hintText: 'Select date',
                suffixIcon: const Icon(Icons.calendar_month),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              controller: TextEditingController(text: _dateText),
            ),
            const SizedBox(height: 14),

            _label('Event Time'),
            const SizedBox(height: 6),
            TextField(
              readOnly: true,
              onTap: _pickTime,
              decoration: InputDecoration(
                hintText: 'Select time',
                suffixIcon: const Icon(Icons.access_time),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              controller: TextEditingController(text: _timeText),
            ),
            const SizedBox(height: 18),

            _label('Number of Guests'),
            const SizedBox(height: 8),
            Row(
              children: [
                _qtyButton(
                  icon: Icons.remove,
                  onTap: () {
                    if (_guests > 1) setState(() => _guests--);
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Center(
                      child: Text(
                        '$_guests',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _qtyButton(
                  icon: Icons.add,
                  onTap: () => setState(() => _guests++),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Price/guest:', style: TextStyle(color: Colors.grey.shade800)),
                Text(
                  'RM ${pkg.pricePerGuest.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Service charge:', style: TextStyle(color: Colors.grey.shade800)),
                Text(
                  'RM ${_serviceCharge.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  'RM ${_total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B3FFF),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _continue,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
  }

  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Icon(icon),
      ),
    );
  }
}
