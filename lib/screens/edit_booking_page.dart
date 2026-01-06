import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/menu_package.dart';

class EditBookingPage extends StatefulWidget {
  final Map<String, dynamic> reservation;

  const EditBookingPage({super.key, required this.reservation});

  @override
  State<EditBookingPage> createState() => _EditBookingPageState();
}

class _EditBookingPageState extends State<EditBookingPage> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late int _guestCount;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with data from Firestore
    _selectedDate = (widget.reservation['eventDate'] as Timestamp).toDate();
    _guestCount = widget.reservation['guests'] ?? 1;

    // Parse time string (HH:mm) back to TimeOfDay
    final timeParts = (widget.reservation['eventTime'] as String).split(':');
    _selectedTime = TimeOfDay(
      hour: int.parse(timeParts[0]),
      minute: int.parse(timeParts[1]),
    );
  }

  // Formatters for display
  String get _dateText => DateFormat('dd MMM yyyy').format(_selectedDate);
  String get _timeText {
    final dt = DateTime(2025, 1, 1, _selectedTime.hour, _selectedTime.minute);
    return DateFormat('h:mm a').format(dt);
  }

  Future<void> _updateBooking() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('reservations')
          .doc(widget.reservation['id'])
          .update({
        'eventDate': Timestamp.fromDate(_selectedDate),
        'eventTime': '${_selectedTime.hour}:${_selectedTime.minute}',
        'guests': _guestCount,
        'totalPrice': _guestCount * (_currentPackage?.pricePerGuest ?? 0),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reservation updated successfully!')),
      );
      context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  MenuPackage? get _currentPackage {
    try {
      return menuPackages.firstWhere(
            (p) => p.name == widget.reservation['packageName'],
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pkg = _currentPackage;
    final double currentTotal = _guestCount * (pkg?.pricePerGuest ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Booking'),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B3FFF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Package Name Header
            Text(
              widget.reservation['packageName'] ?? 'Package Info',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 1. Event Date Picker UI
            const Text("Event Date", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildPickerField(
              text: _dateText,
              icon: Icons.calendar_today_outlined,
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),

            // 2. Event Time Picker UI
            const Text("Event Time", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildPickerField(
              text: _timeText,
              icon: Icons.access_time,
              onTap: _pickTime,
              isTime: true,
            ),
            const SizedBox(height: 16),

            // 3. Number of Guests Counter UI
            const Text("Number of Guests", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildGuestCounter(),

            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),

            // 4. Total Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text(
                  "RM ${currentTotal.toStringAsFixed(0)}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4B3FFF)),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 5. Save Changes Button
            SizedBox(
              width: double.infinity,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _updateBooking,
                child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget for Date and Time Pickers
  Widget _buildPickerField({required String text, required IconData icon, required VoidCallback onTap, bool isTime = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: isTime ? const Color(0xFF4B3FFF) : Colors.grey.shade400, width: isTime ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(text, style: const TextStyle(fontSize: 15)),
            Icon(icon, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  // Widget for the +/- Guest Counter
  Widget _buildGuestCounter() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => setState(() => _guestCount > 1 ? _guestCount-- : null),
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Center(
              child: Text("$_guestCount", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _guestCount++),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  // Logic for Date/Time Pickers
  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }
}