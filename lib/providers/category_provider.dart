import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_category.dart';
import 'supabase_provider.dart';

final categoriesProvider = FutureProvider<List<ServiceCategory>>((ref) async {
  return ref.watch(supabaseServiceProvider).getCategories();
});
