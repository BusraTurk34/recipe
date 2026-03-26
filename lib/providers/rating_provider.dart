import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/rating.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

/// Kullanıcının belirli bir tarife verdiği puanı getiren provider
final userRatingProvider =
    FutureProvider.family<Rating?, int>((ref, recipeId) async {
  ref.watch(authStateProvider);
  final service = ref.read(supabaseServiceProvider);
  return service.getUserRating(recipeId);
});

/// Puanlama işlemleri için notifier
class RatingNotifier extends StateNotifier<AsyncValue<void>> {
  final SupabaseService _service;
  final Ref _ref;

  RatingNotifier(this._service, this._ref) : super(const AsyncData(null));

  Future<bool> rateRecipe(int recipeId, int score) async {
    state = const AsyncLoading();
    try {
      await _service.rateRecipe(recipeId, score);
      // Puanları ve tarif detayını yenile
      _ref.invalidate(userRatingProvider(recipeId));
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final ratingNotifierProvider =
    StateNotifierProvider<RatingNotifier, AsyncValue<void>>((ref) {
  return RatingNotifier(ref.read(supabaseServiceProvider), ref);
});
