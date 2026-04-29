import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/comment.dart';
import 'auth_provider.dart';

final recipeCommentsProvider = FutureProvider.family<List<Comment>, int>((ref, recipeId) async {
  final service = ref.watch(supabaseServiceProvider);
  return service.getComments(recipeId);
});

class CommentNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  CommentNotifier(this._ref) : super(const AsyncData(null));

  Future<bool> addComment(int recipeId, String content) async {
    state = const AsyncLoading();
    try {
      final service = _ref.read(supabaseServiceProvider);
      await service.addComment(recipeId, content);
      
      // Yorum eklendikten sonra listeyi yenile
      _ref.invalidate(recipeCommentsProvider(recipeId));
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> deleteComment(int recipeId, int commentId) async {
    state = const AsyncLoading();
    try {
      final service = _ref.read(supabaseServiceProvider);
      await service.deleteComment(commentId);
      
      // Yorum silindikten sonra listeyi yenile
      _ref.invalidate(recipeCommentsProvider(recipeId));
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final commentNotifierProvider = StateNotifierProvider<CommentNotifier, AsyncValue<void>>((ref) {
  return CommentNotifier(ref);
});
