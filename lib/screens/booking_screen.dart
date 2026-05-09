import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/service_provider.dart';
import '../models/booking.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import 'booking_success_screen.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final ServiceProvider provider;

  const BookingScreen({super.key, required this.provider});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _confirmBooking() async {
    setState(() => _isSubmitting = true);

    final user = ref.read(userProfileProvider);
    if (user == null) return;

    final booking = Booking(
      id: '', // Supabase will generate UUID
      customerId: user.id,
      providerId: widget.provider.id,
      providerName: widget.provider.name,
      service: widget.provider.category,
      scheduledDate: _selectedDate,
      scheduledTime: _selectedTime,
      status: BookingStatus.pending,
      totalAmount: widget.provider.pricePerHour + 150, // Base + Service Fee
      userNote: _noteController.text,
    );

    try {
      await ref.read(bookingsProvider.notifier).addBooking(booking);
      
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(providerName: widget.provider.name),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProviderSummary(),
            const SizedBox(height: 32),
            const Text('Select Date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildPickerTile(
              Icons.calendar_today,
              'Date',
              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              _selectDate,
            ),
            const SizedBox(height: 24),
            const Text('Select Time', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildPickerTile(
              Icons.access_time,
              'Time',
              _selectedTime.format(context),
              _selectTime,
            ),
            const SizedBox(height: 32),
            const Text('Service Note (Optional)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe the issue or instructions...',
                fillColor: FixifyTheme.background,
                filled: true,
              ),
            ),
            const SizedBox(height: 32),
            _buildPriceSummary(),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _confirmBooking,
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Confirm Booking'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FixifyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: widget.provider.avatarColor,
            child: Text(widget.provider.imageInitial, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.provider.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(widget.provider.category, style: const TextStyle(color: FixifyTheme.textSecondary, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickerTile(IconData icon, String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: FixifyTheme.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: FixifyTheme.primary),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(value, style: const TextStyle(color: FixifyTheme.primary, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 14, color: FixifyTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary() {
    final double total = widget.provider.pricePerHour + 150;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Base Price (1hr)', style: TextStyle(color: FixifyTheme.textSecondary)),
            Text('₹${widget.provider.pricePerHour.toInt()}'),
          ],
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Service Fee', style: TextStyle(color: FixifyTheme.textSecondary)),
            Text('₹150'),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Estimated Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('₹${total.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: FixifyTheme.primary)),
          ],
        ),
      ],
    );
  }
}
