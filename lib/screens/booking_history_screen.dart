import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/booking.dart';
import '../providers/booking_provider.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
            ],
            indicatorColor: FixifyTheme.primary,
            labelColor: FixifyTheme.primary,
            unselectedLabelColor: FixifyTheme.textSecondary,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: bookingsAsync.when(
                data: (bookings) {
                  final active = bookings.where((b) => b.status != BookingStatus.completed && b.status != BookingStatus.cancelled).toList();
                  final completed = bookings.where((b) => b.status == BookingStatus.completed || b.status == BookingStatus.cancelled).toList();
                  
                  return TabBarView(
                    children: [
                      _buildBookingList(active, context, ref),
                      _buildBookingList(completed, context, ref),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList(List<Booking> bookings, BuildContext context, WidgetRef ref) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 64, color: FixifyTheme.textSecondary.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No bookings found', style: TextStyle(color: FixifyTheme.textSecondary)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(bookingsProvider.notifier).fetchBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return _BookingCard(booking: booking);
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;

  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FixifyTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.service,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              _buildStatusBadge(booking.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: FixifyTheme.textSecondary),
              const SizedBox(width: 8),
              Text(booking.providerName, style: const TextStyle(color: FixifyTheme.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: FixifyTheme.textSecondary),
              const SizedBox(width: 8),
              Text(
                '${booking.scheduledDate.day}/${booking.scheduledDate.month} at ${booking.scheduledTime.format(context)}',
                style: const TextStyle(color: FixifyTheme.textSecondary),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: ₹${booking.totalAmount.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: FixifyTheme.primary),
              ),
              if (booking.status == BookingStatus.pending)
                TextButton(
                  onPressed: () {},
                  child: const Text('Cancel', style: TextStyle(color: FixifyTheme.error)),
                )
              else if (booking.status == BookingStatus.completed && booking.userRating == null)
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 36),
                    backgroundColor: FixifyTheme.warning,
                  ),
                  child: const Text('Rate Now'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BookingStatus status) {
    Color color;
    String label;

    switch (status) {
      case BookingStatus.pending:
        color = FixifyTheme.warning;
        label = 'Pending';
        break;
      case BookingStatus.accepted:
        color = FixifyTheme.primary;
        label = 'Accepted';
        break;
      case BookingStatus.inProgress:
        color = Colors.orange;
        label = 'In Progress';
        break;
      case BookingStatus.completed:
        color = FixifyTheme.success;
        label = 'Completed';
        break;
      case BookingStatus.cancelled:
        color = FixifyTheme.error;
        label = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
