import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification.dart';
import 'supabase_provider.dart';
import 'auth_provider.dart';

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  final user = ref.watch(userProfileProvider);
  if (user == null) return [];
  return ref.watch(supabaseServiceProvider).getNotifications(user.id);
});
