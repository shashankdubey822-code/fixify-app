import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking.dart';
import '../services/supabase_service.dart';
import 'supabase_provider.dart';
import 'auth_provider.dart';

final bookingsProvider = StateNotifierProvider<BookingsNotifier, AsyncValue<List<Booking>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  final user = ref.watch(userProfileProvider);
  return BookingsNotifier(service, user?.id, user?.role.name == 'provider');
});

class BookingsNotifier extends StateNotifier<AsyncValue<List<Booking>>> {
  final SupabaseService _service;
  final String? _userId;
  final bool _isProvider;

  BookingsNotifier(this._service, this._userId, this._isProvider) : super(const AsyncValue.loading()) {
    if (_userId != null) {
      fetchBookings();
    }
  }

  Future<void> fetchBookings() async {
    state = const AsyncValue.loading();
    try {
      final bookings = await _service.getBookings(_userId!, isProvider: _isProvider);
      state = AsyncValue.data(bookings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addBooking(Booking booking) async {
    try {
      final newBooking = await _service.createBooking(booking);
      state.whenData((list) {
        state = AsyncValue.data([newBooking, ...list]);
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _service.updateBookingStatus(id, status);
      fetchBookings(); // Refresh list
    } catch (e) {
      // Handle error
    }
  }
}
