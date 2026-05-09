import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../models/service_category.dart';
import '../models/service_provider.dart';
import '../models/booking.dart';
import '../models/notification.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- AUTH ---

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'role': role},
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // --- PROFILE ---

  Future<AppUser?> getProfile(String id) async {
    try {
      final data = await _client.from('profiles').select().eq('id', id).maybeSingle();
      if (data == null) return null;
      return AppUser.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateWallet(String id, double newBalance) async {
    await _client.from('profiles').update({'wallet_balance': newBalance}).eq('id', id);
  }

  // --- CATEGORIES ---

  Future<List<ServiceCategory>> getCategories() async {
    final data = await _client.from('categories').select().order('name');
    return (data as List).map((e) => ServiceCategory.fromJson(e)).toList();
  }

  // --- PROVIDERS ---

  Future<List<ServiceProvider>> getProviders({String? categoryId}) async {
    // Force profiles join with the correct foreign key name
    var query = _client.from('providers').select('''
      *,
      profiles!providers_id_fkey (name)
    ''');
    
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    
    final data = await query.order('rating', ascending: false);
    return (data as List).map((e) => ServiceProvider.fromJson(e)).toList();
  }

  // --- BOOKINGS ---

  Future<List<Booking>> getBookings(String userId, {bool isProvider = false}) async {
    final column = isProvider ? 'provider_id' : 'customer_id';
    // Simplified query to ensure data is returned even if joins are complex
    final data = await _client.from('bookings').select().eq(column, userId).order('scheduled_at', ascending: false);
    
    return (data as List).map((e) => Booking.fromJson(e)).toList();
  }

  Future<Booking> createBooking(Booking booking) async {
    final data = await _client.from('bookings').insert(booking.toJson()).select('''
      *,
      profiles!bookings_provider_id_fkey (name)
    ''').single();
    return Booking.fromJson(data);
  }

  Future<void> updateBookingStatus(String id, String status) async {
    await _client.from('bookings').update({'status': status}).eq('id', id);
  }

  // --- NOTIFICATIONS ---

  Future<List<AppNotification>> getNotifications(String userId) async {
    final data = await _client.from('notifications').select().eq('user_id', userId).order('created_at', ascending: false);
    return (data as List).map((e) => AppNotification.fromJson(e)).toList();
  }

  // --- REAL-TIME ---
  
  // Real-time stream for bookings
  Stream<List<Map<String, dynamic>>> streamBookingsRaw(String userId, {bool isProvider = false}) {
    final column = isProvider ? 'provider_id' : 'customer_id';
    return _client
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq(column, userId)
        .order('scheduled_at');
  }
}
