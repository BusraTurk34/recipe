import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/rating_provider.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeDetailProvider(recipeId));
    final userRatingAsync = ref.watch(userRatingProvider(recipeId));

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
                                          recipeId, rating.toInt());
                                  // Tarif detayını yenile (güncel ortalama)
                                  ref.invalidate(
                                      recipeDetailProvider(recipeId));
                                  ref.invalidate(recipesProvider);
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

                      const SizedBox(height: 40),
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
