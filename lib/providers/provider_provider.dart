import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_provider.dart';
import 'supabase_provider.dart';

final allProvidersProvider = FutureProvider<List<ServiceProvider>>((ref) async {
  return ref.watch(supabaseServiceProvider).getProviders();
});

final providersByCategoryProvider = FutureProvider.family<List<ServiceProvider>, String>((ref, categoryId) async {
  return ref.watch(supabaseServiceProvider).getProviders(categoryId: categoryId);
});
