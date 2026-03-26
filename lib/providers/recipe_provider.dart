import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipe.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

/// Arama text provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Seçili kategori provider
final selectedCategoryProvider = StateProvider<int?>((ref) => null);

/// Tarifleri filtreleme ve arama ile getiren provider
final recipesProvider = FutureProvider<List<Recipe>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final categoryId = ref.watch(selectedCategoryProvider);

  return service.getRecipes(
    categoryId: categoryId,
    searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
  );
});

/// Tek tarif detayı
final recipeDetailProvider =
    FutureProvider.family<Recipe?, int>((ref, id) async {
  final service = ref.read(supabaseServiceProvider);
  return service.getRecipeById(id);
});

/// Tarif CRUD işlemleri için notifier (admin)
class RecipeNotifier extends StateNotifier<AsyncValue<void>> {
  final SupabaseService _service;
  final Ref _ref;

  RecipeNotifier(this._service, this._ref) : super(const AsyncData(null));

  Future<bool> createRecipe(Recipe recipe) async {
    state = const AsyncLoading();
    try {
      await _service.createRecipe(recipe);
      _ref.invalidate(recipesProvider);
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> updateRecipe(int id, Recipe recipe) async {
    state = const AsyncLoading();
    try {
      await _service.updateRecipe(id, recipe);
      _ref.invalidate(recipesProvider);
      _ref.invalidate(recipeDetailProvider(id));
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> deleteRecipe(int id) async {
    state = const AsyncLoading();
    try {
      await _service.deleteRecipe(id);
      _ref.invalidate(recipesProvider);
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final recipeNotifierProvider =
    StateNotifierProvider<RecipeNotifier, AsyncValue<void>>((ref) {
  return RecipeNotifier(ref.read(supabaseServiceProvider), ref);
});
