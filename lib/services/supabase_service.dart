import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/recipe.dart';
import '../models/category.dart';
import '../models/rating.dart';
import '../models/profile.dart';
import '../models/comment.dart';
class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ==================== AUTH ====================

  /// Mevcut oturum açmış kullanıcı
  User? get currentUser => _client.auth.currentUser;

  /// Auth state değişikliklerini dinle
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// E-posta ve şifre ile kayıt ol
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
    String role = 'user',
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username, 'role': role},
    );
  }

  /// E-posta ve şifre ile giriş yap
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Çıkış yap
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ==================== PROFILE ====================

  /// Mevcut kullanıcının profilini getir
  Future<Profile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromJson(data);
  }

  /// Kullanıcının admin olup olmadığını kontrol et
  Future<bool> isAdmin() async {
    final profile = await getCurrentProfile();
    return profile?.isAdmin ?? false;
  }

  // ==================== CATEGORIES ====================

  /// Tüm kategorileri getir
  Future<List<Category>> getCategories() async {
    final data = await _client
        .from('categories')
        .select()
        .order('name');

    return (data as List).map((json) => Category.fromJson(json)).toList();
  }

  // ==================== RECIPES ====================

  /// Tüm tarifleri getir (kategori bilgisiyle birlikte)
  Future<List<Recipe>> getRecipes({
    int? categoryId,
    String? searchQuery,
  }) async {
    var query = _client
        .from('recipes')
        .select('*, categories(name)');

    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('title', '%$searchQuery%');
    }

    final data = await query.order('created_at', ascending: false);

    return (data as List).map((json) => Recipe.fromJson(json)).toList();
  }

  /// Tek bir tarifi getir
  Future<Recipe?> getRecipeById(int id) async {
    final data = await _client
        .from('recipes')
        .select('*, categories(name)')
        .eq('id', id)
        .maybeSingle();

    if (data == null) return null;
    return Recipe.fromJson(data);
  }

  /// Yeni tarif ekle (sadece admin)
  Future<Recipe> createRecipe(Recipe recipe) async {
    final data = await _client
        .from('recipes')
        .insert(recipe.toJson())
        .select('*, categories(name)')
        .single();

    return Recipe.fromJson(data);
  }

  /// Tarif güncelle (sadece admin)
  Future<Recipe> updateRecipe(int id, Recipe recipe) async {
    final data = await _client
        .from('recipes')
        .update(recipe.toJson())
        .eq('id', id)
        .select('*, categories(name)')
        .single();

    return Recipe.fromJson(data);
  }

  /// Tarif sil (sadece admin)
  Future<void> deleteRecipe(int id) async {
    await _client.from('recipes').delete().eq('id', id);
  }

  // ==================== RATINGS ====================

  /// Kullanıcının bir tarife verdiği puanı getir
  Future<Rating?> getUserRating(int recipeId) async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('ratings')
        .select()
        .eq('user_id', user.id)
        .eq('recipe_id', recipeId)
        .maybeSingle();

    if (data == null) return null;
    return Rating.fromJson(data);
  }

  /// Puan ver veya güncelle (upsert)
  Future<void> rateRecipe(int recipeId, int score) async {
    final user = currentUser;
    if (user == null) throw Exception('Giriş yapmalısınız');

    await _client.from('ratings').upsert(
      {
        'user_id': user.id,
        'recipe_id': recipeId,
        'score': score,
        'updated_at': DateTime.now().toIso8601String(),
      },
      onConflict: 'user_id,recipe_id',
    );
  }

  // ==================== COMMENTS ====================

  /// Get comments for a recipe
  Future<List<Comment>> getComments(int recipeId) async {
    final data = await _client
        .from('comments')
        .select('*, profiles(username)')
        .eq('recipe_id', recipeId)
        .order('created_at', ascending: true);

    return (data as List).map((json) => Comment.fromJson(json)).toList();
  }

  /// Add a comment
  Future<Comment> addComment(int recipeId, String content) async {
    final user = currentUser;
    if (user == null) throw Exception('Giriş yapmalısınız');

    final data = await _client
        .from('comments')
        .insert({
          'user_id': user.id,
          'recipe_id': recipeId,
          'content': content,
        })
        .select('*, profiles(username)')
        .single();
        
    return Comment.fromJson(data);
  }

  /// Delete a comment
  Future<void> deleteComment(int commentId) async {
    final user = currentUser;
    if (user == null) throw Exception('Giriş yapmalısınız');

    await _client
        .from('comments')
        .delete()
        .eq('id', commentId)
        .eq('user_id', user.id); // Sadece kendi yorumunu silebilir
  }
}

