import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';
import 'supabase_provider.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseServiceProvider).authStateChanges;
});

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, AppUser?>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return UserProfileNotifier(service);
});

class UserProfileNotifier extends StateNotifier<AppUser?> {
  final SupabaseService _service;

  UserProfileNotifier(this._service) : super(null) {
    _init();
  }

  void _init() {
    final user = _service.currentUser;
    if (user != null) {
      fetchProfile(user.id);
    }
  }

  Future<void> fetchProfile(String id) async {
    final profile = await _service.getProfile(id);
    state = profile;
  }

  void clear() {
    state = null;
  }

  void setMockUser(AppUser user) {
    state = user;
  }

  Future<void> updateWallet(double amount) async {
    if (state != null) {
      final newBalance = state!.walletBalance + amount;
      await _service.updateWallet(state!.id, newBalance);
      state = state!.copyWith(walletBalance: newBalance);
    }
  }
}
