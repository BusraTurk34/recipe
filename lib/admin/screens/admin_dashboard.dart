import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/recipe_provider.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(recipesProvider);
    final isAdminAsync = ref.watch(isAdminProvider);

    return isAdminAsync.when(
      data: (isAdmin) {
        if (!isAdmin) {
          // Admin değilse geri yönlendir
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.go('/');
          });
          return const Scaffold(
            body: Center(child: Text('Yetkiniz yok')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Paneli'),
            actions: [
              // Kullanıcı tarafına geç
              IconButton(
                icon: const Icon(Icons.phone_android),
                tooltip: 'Kullanıcı Paneline Geç',
                onPressed: () => context.go('/'),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Çıkış Yap',
                onPressed: () async {
                  await ref.read(authNotifierProvider.notifier).signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/admin/recipe/new'),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Yeni Tarif'),
          ),
          body: recipesAsync.when(
            data: (recipes) {
              if (recipes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant_menu,
                          size: 72, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('Henüz tarif eklenmemiş'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => context.push('/admin/recipe/new'),
                        icon: const Icon(Icons.add),
                        label: const Text('İlk Tarifi Ekle'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: recipe.imageUrl.isNotEmpty
                              ? Image.network(recipe.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.restaurant),
                                      ))
                              : Container(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                  child: Icon(Icons.restaurant,
                                      color: AppTheme.primaryColor),
                                ),
                        ),
                      ),
                      title: Text(recipe.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${recipe.categoryName ?? 'Kategorisiz'} • ⭐ ${recipe.avgRating.toStringAsFixed(1)} (${recipe.ratingCount})',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            context.push('/admin/recipe/edit/${recipe.id}');
                          } else if (value == 'delete') {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Tarifi Sil'),
                                content: Text(
                                    '"${recipe.title}" silinecek. Emin misiniz?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('İptal'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppTheme.errorColor),
                                    child: const Text('Sil'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await ref
                                  .read(recipeNotifierProvider.notifier)
                                  .deleteRecipe(recipe.id);
                            }
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 18),
                                  SizedBox(width: 8),
                                  Text('Düzenle'),
                                ],
                              )),
                          PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete,
                                      size: 18, color: AppTheme.errorColor),
                                  const SizedBox(width: 8),
                                  Text('Sil',
                                      style: TextStyle(
                                          color: AppTheme.errorColor)),
                                ],
                              )),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Hata: $e')),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Hata: $e'))),
    );
  }
}
