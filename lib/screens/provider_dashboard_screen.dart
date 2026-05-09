import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/booking.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/supabase_provider.dart';
import 'login_screen.dart';

class ProviderDashboardScreen extends ConsumerStatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  ConsumerState<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends ConsumerState<ProviderDashboardScreen> {
  ProviderStatus _myStatus = ProviderStatus.available;
  int _dashIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);
    final bookingsAsync = ref.watch(bookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getPageTitle()),
        actions: [
          if (_dashIndex == 0) _buildStatusToggle(),
          const SizedBox(width: 8),
        ],
      ),
      body: bookingsAsync.when(
        data: (bookings) => _buildBody(bookings, user),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  String _getPageTitle() {
    switch (_dashIndex) {
      case 0: return 'Provider Dashboard';
      case 1: return 'Job History';
      case 2: return 'My Account';
      default: return 'Dashboard';
    }
  }

  Widget _buildBody(List<Booking> bookings, AppUser? user) {
    switch (_dashIndex) {
      case 0: // Active Jobs
        final activeJobs = bookings.where((b) => b.status != BookingStatus.completed && b.status != BookingStatus.cancelled).toList();
        return Column(
          children: [
            _buildEarningsOverview(bookings),
            Expanded(child: _buildBookingList(activeJobs, 'No active job requests')),
          ],
        );
      case 1: // History
        final historyJobs = bookings.where((b) => b.status == BookingStatus.completed || b.status == BookingStatus.cancelled).toList();
        return _buildBookingList(historyJobs, 'No job history found');
      case 2: // Account
        return _buildAccountPage(user);
      default:
        return const Center(child: Text('Error'));
    }
  }

  Widget _buildStatusToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _myStatus == ProviderStatus.available ? FixifyTheme.success.withOpacity(0.1) : FixifyTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _myStatus == ProviderStatus.available ? FixifyTheme.success : FixifyTheme.error,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _myStatus == ProviderStatus.available ? 'Online' : 'Offline',
            style: TextStyle(
              color: _myStatus == ProviderStatus.available ? FixifyTheme.success : FixifyTheme.error,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Switch(
            value: _myStatus == ProviderStatus.available,
            onChanged: (val) => setState(() => _myStatus = val ? ProviderStatus.available : ProviderStatus.offline),
            activeColor: FixifyTheme.success,
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsOverview(List<Booking> bookings) {
    final double totalEarnings = bookings
        .where((b) => b.status == BookingStatus.completed)
        .fold(0, (sum, item) => sum + item.totalAmount);
        
    final int completedCount = bookings.where((b) => b.status == BookingStatus.completed).length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: FixifyTheme.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDashStat('Earnings', '₹${totalEarnings.toInt()}', Icons.account_balance_wallet, FixifyTheme.primary),
          _buildDashStat('Jobs', '$completedCount', Icons.task_alt, FixifyTheme.success),
          _buildDashStat('Rating', '4.9', Icons.star, FixifyTheme.warning),
        ],
      ),
    );
  }

  Widget _buildDashStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: FixifyTheme.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildBookingList(List<Booking> bookings, String emptyMsg) {
    if (bookings.isEmpty) return Center(child: Text(emptyMsg));

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _JobRequestCard(booking: booking);
      },
    );
  }

  Widget _buildAccountPage(AppUser? user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: FixifyTheme.primary,
            child: Icon(Icons.engineering, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(user?.name ?? 'Provider Name', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(user?.email ?? '', style: const TextStyle(color: FixifyTheme.textSecondary)),
          const SizedBox(height: 40),
          _buildMenuTile(Icons.history, 'Full Earnings Report', () {}),
          _buildMenuTile(Icons.verified_user_outlined, 'Verification Documents', () {}),
          _buildMenuTile(Icons.settings_outlined, 'App Settings', () {}),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(supabaseServiceProvider).signOut();
                ref.read(userProfileProvider.notifier).clear();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: FixifyTheme.error),
              label: const Text('Logout', style: TextStyle(color: FixifyTheme.error)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: FixifyTheme.error),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: FixifyTheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }

  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _dashIndex,
      onDestinationSelected: (i) => setState(() => _dashIndex = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Jobs'),
        NavigationDestination(icon: Icon(Icons.history_outlined), label: 'History'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
      ],
    );
  }
}

class _JobRequestCard extends ConsumerWidget {
  final Booking booking;
  const _JobRequestCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FixifyTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(booking.service, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('₹${booking.totalAmount.toInt()}', style: const TextStyle(color: FixifyTheme.primary, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: FixifyTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${booking.scheduledDate.day}/${booking.scheduledDate.month} at ${booking.scheduledTime.format(context)}',
                style: const TextStyle(color: FixifyTheme.textSecondary, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (booking.status == BookingStatus.pending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(bookingsProvider.notifier).updateStatus(booking.id, 'accepted');
                    },
                    child: const Text('Accept'),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: FixifyTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Text(
                  'Job ${booking.status.name.toUpperCase()}',
                  style: const TextStyle(color: FixifyTheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
