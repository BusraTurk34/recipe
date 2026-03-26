import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import 'auth_provider.dart';

/// Tüm kategorileri getiren provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return service.getCategories();
});
