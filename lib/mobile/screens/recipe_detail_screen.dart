import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/rating_provider.dart';
import '../../providers/comment_provider.dart';
import '../../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipeAsync = ref.watch(recipeDetailProvider(widget.recipeId));
    final userRatingAsync = ref.watch(userRatingProvider(widget.recipeId));
    final commentsAsync = ref.watch(recipeCommentsProvider(widget.recipeId));
    
    final authState = ref.watch(authStateProvider).valueOrNull;
    final isLoggedIn = authState?.session != null;
    final currentUserId = authState?.session?.user.id;

    return Scaffold(
      body: recipeAsync.when(
        data: (recipe) {
          if (recipe == null) {
            return const Center(child: Text('Tarif bulunamadı'));
          }

          return CustomScrollView(
            slivers: [
              // Görsel başlık
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    recipe.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                    ),
                  ),
                  background: recipe.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: recipe.imageUrl,
                          fit: BoxFit.cover,
                          color: Colors.black26,
                          colorBlendMode: BlendMode.darken,
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppTheme.primaryColor,
                                AppTheme.primaryDark,
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(Icons.restaurant,
                                size: 80, color: Colors.white38),
                          ),
                        ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kategori ve bilgiler
                      Row(
                        children: [
                          if (recipe.categoryName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.secondaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                recipe.categoryName!,
                                style: TextStyle(
                                  color: AppTheme.secondaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          const Spacer(),
                          Icon(Icons.star,
                              size: 20, color: AppTheme.starColor),
                          const SizedBox(width: 4),
                          Text(
                            recipe.avgRating > 0
                                ? '${recipe.avgRating.toStringAsFixed(1)} (${recipe.ratingCount})'
                                : 'Henüz puan yok',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),

                      if (recipe.prepTimeMinutes > 0) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.access_time,
                                size: 18, color: AppTheme.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              '${recipe.prepTimeMinutes} dakika',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],

                      if (recipe.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(recipe.description,
                            style: Theme.of(context).textTheme.bodyLarge),
                      ],

                      // Puanlama bölümü
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.starColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppTheme.starColor.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Bu tarifi puanlayın',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            
                            if (isLoggedIn) ...[
                              userRatingAsync.when(
                                data: (existingRating) => RatingBar.builder(
                                  initialRating:
                                      existingRating?.score.toDouble() ?? 0,
                                  minRating: 1,
                                  direction: Axis.horizontal,
                                  allowHalfRating: false,
                                  itemCount: 5,
                                  itemSize: 40,
                                  itemPadding: const EdgeInsets.symmetric(
                                      horizontal: 4),
                                  itemBuilder: (context, _) => Icon(
                                    Icons.star,
                                    color: AppTheme.starColor,
                                  ),
                                  unratedColor:
                                      AppTheme.starColor.withValues(alpha: 0.2),
                                  onRatingUpdate: (rating) async {
                                    await ref
                                        .read(ratingNotifierProvider.notifier)
                                        .rateRecipe(
                                            widget.recipeId, rating.toInt());
                                    ref.invalidate(
                                        recipeDetailProvider(widget.recipeId));
                                    ref.invalidate(recipesProvider);
                                    ref.invalidate(userRatingProvider(widget.recipeId));
                                  },
                                ),
                                loading: () =>
                                    const CircularProgressIndicator(
                                        strokeWidth: 2),
                                error: (_, __) =>
                                    const Text('Puan yüklenemedi'),
                              ),
                              if (userRatingAsync.valueOrNull != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Puanınız: ${userRatingAsync.valueOrNull!.score}/5',
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13),
                                ),
                              ],
                            ] else ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.info_outline, size: 18, color: AppTheme.textSecondary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Puan vermek ve yorum yapmak için',
                                    style: TextStyle(color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => context.push('/login'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Giriş Yap'),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Malzemeler
                      if (recipe.ingredients.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text('Malzemeler',
                            style:
                                Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        ...recipe.ingredients.map(
                          (ingredient) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(ingredient,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      // Yapılış adımları
                      if (recipe.steps.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text('Yapılışı',
                            style:
                                Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        ...recipe.steps.asMap().entries.map(
                              (entry) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${entry.key + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        entry.value,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ],
                      
                      const SizedBox(height: 32),
                      const Divider(),
                      const SizedBox(height: 16),
                      
                      // Yorumlar Başlığı
                      Text('Yorumlar',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 16),

                      // Yorum ekleme kutusu (Sadece giriş yapmışsa)
                      if (isLoggedIn) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                              child: Icon(Icons.person, color: AppTheme.primaryColor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                maxLines: 3,
                                minLines: 1,
                                decoration: InputDecoration(
                                  hintText: 'Bir yorum yazın...',
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () async {
                                final text = _commentController.text.trim();
                                if (text.isNotEmpty) {
                                  await ref.read(commentNotifierProvider.notifier)
                                      .addComment(widget.recipeId, text);
                                  _commentController.clear();
                                }
                              },
                              icon: Icon(Icons.send, color: AppTheme.primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Yorum Listesi
                      commentsAsync.when(
                        data: (comments) {
                          if (comments.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Text('Henüz yorum yapılmamış. İlk yorumu siz yapın!', 
                                  style: TextStyle(color: Colors.grey.shade600),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                          
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: comments.length,
                            separatorBuilder: (context, index) => const Divider(height: 32),
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              final isMyComment = currentUserId == comment.userId;
                              
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.grey.shade200,
                                    child: const Icon(Icons.person, color: Colors.grey),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              comment.username ?? 'Anonim Kullanıcı',
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              DateFormat('dd.MM.yyyy HH:mm').format(comment.createdAt.toLocal()),
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                            ),
                                            const Spacer(),
                                            if (isMyComment)
                                              InkWell(
                                                onTap: () async {
                                                  // Yorum silme işlemi
                                                  final confirm = await showDialog<bool>(
                                                    context: context,
                                                    builder: (ctx) => AlertDialog(
                                                      title: const Text('Yorumu Sil'),
                                                      content: const Text('Bu yorumu silmek istediğinize emin misiniz?'),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () => Navigator.pop(ctx, false),
                                                          child: const Text('İptal'),
                                                        ),
                                                        TextButton(
                                                          onPressed: () => Navigator.pop(ctx, true),
                                                          child: Text('Sil', style: TextStyle(color: AppTheme.errorColor)),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                  
                                                  if (confirm == true) {
                                                    await ref.read(commentNotifierProvider.notifier)
                                                        .deleteComment(widget.recipeId, comment.id);
                                                  }
                                                },
                                                child: Padding(
                                                  padding: const EdgeInsets.all(4.0),
                                                  child: Icon(Icons.delete_outline, size: 18, color: AppTheme.errorColor),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(comment.content),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(),
                        )),
                        error: (error, _) => Text('Yorumlar yüklenirken hata oluştu: $error', style: TextStyle(color: AppTheme.errorColor)),
                      ),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Hata: $e',
              style: TextStyle(color: AppTheme.errorColor)),
        ),
      ),
    );
  }
}

