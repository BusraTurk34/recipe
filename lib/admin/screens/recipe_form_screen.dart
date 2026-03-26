import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/recipe.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/category_provider.dart';

class RecipeFormScreen extends ConsumerStatefulWidget {
  final int? recipeId; // null ise yeni tarif, varsa düzenleme

  const RecipeFormScreen({super.key, this.recipeId});

  @override
  ConsumerState<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends ConsumerState<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _prepTimeController = TextEditingController();

  int? _selectedCategoryId;
  final List<TextEditingController> _ingredientControllers = [];
  final List<TextEditingController> _stepControllers = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _prepTimeController.dispose();
    for (var c in _ingredientControllers) {
      c.dispose();
    }
    for (var c in _stepControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _initializeForEdit(Recipe recipe) {
    if (_isInitialized) return;
    _isInitialized = true;

    _titleController.text = recipe.title;
    _descriptionController.text = recipe.description;
    _imageUrlController.text = recipe.imageUrl;
    _prepTimeController.text =
        recipe.prepTimeMinutes > 0 ? recipe.prepTimeMinutes.toString() : '';
    _selectedCategoryId = recipe.categoryId;

    for (var ingredient in recipe.ingredients) {
      _ingredientControllers.add(TextEditingController(text: ingredient));
    }
    for (var step in recipe.steps) {
      _stepControllers.add(TextEditingController(text: step));
    }

    if (_ingredientControllers.isEmpty) {
      _ingredientControllers.add(TextEditingController());
    }
    if (_stepControllers.isEmpty) {
      _stepControllers.add(TextEditingController());
    }
  }

  void _initializeForNew() {
    if (_isInitialized) return;
    _isInitialized = true;
    _ingredientControllers.add(TextEditingController());
    _stepControllers.add(TextEditingController());
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final recipe = Recipe(
      id: widget.recipeId ?? 0,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      ingredients: _ingredientControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      steps: _stepControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      imageUrl: _imageUrlController.text.trim(),
      categoryId: _selectedCategoryId,
      prepTimeMinutes: int.tryParse(_prepTimeController.text) ?? 0,
    );

    bool success;
    if (widget.recipeId != null) {
      success = await ref
          .read(recipeNotifierProvider.notifier)
          .updateRecipe(widget.recipeId!, recipe);
    } else {
      success =
          await ref.read(recipeNotifierProvider.notifier).createRecipe(recipe);
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final isEdit = widget.recipeId != null;

    // Düzenleme modunda ise mevcut tarifi yükle
    if (isEdit) {
      final recipeAsync = ref.watch(recipeDetailProvider(widget.recipeId!));
      recipeAsync.whenData((recipe) {
        if (recipe != null) _initializeForEdit(recipe);
      });

      if (!_isInitialized) {
        return Scaffold(
          appBar: AppBar(title: const Text('Yükleniyor...')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
    } else {
      _initializeForNew();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Tarifi Düzenle' : 'Yeni Tarif'),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _handleSave,
            icon: _isLoading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child:
                        CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: const Text('Kaydet'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Başlık
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Tarif Başlığı *',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Başlık gerekli' : null,
              ),
              const SizedBox(height: 16),

              // Açıklama
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Görsel URL
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Görsel URL',
                  prefixIcon: Icon(Icons.image),
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 16),

              // Kategori seçimi
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: categories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedCategoryId = v),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Kategoriler yüklenemedi'),
              ),
              const SizedBox(height: 16),

              // Hazırlık süresi
              TextFormField(
                controller: _prepTimeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hazırlık Süresi (dk)',
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),

              // Malzemeler
              const SizedBox(height: 24),
              _buildSectionHeader(
                'Malzemeler',
                onAdd: () => setState(
                    () => _ingredientControllers.add(TextEditingController())),
              ),
              const SizedBox(height: 8),
              ..._ingredientControllers.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: entry.value,
                          decoration: InputDecoration(
                            hintText: 'Malzeme ${entry.key + 1}',
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_ingredientControllers.length > 1)
                        IconButton(
                          icon: Icon(Icons.remove_circle_outline,
                              color: AppTheme.errorColor, size: 20),
                          onPressed: () => setState(() {
                            _ingredientControllers[entry.key].dispose();
                            _ingredientControllers.removeAt(entry.key);
                          }),
                        ),
                    ],
                  ),
                );
              }),

              // Yapılış adımları
              const SizedBox(height: 24),
              _buildSectionHeader(
                'Yapılış Adımları',
                onAdd: () => setState(
                    () => _stepControllers.add(TextEditingController())),
              ),
              const SizedBox(height: 8),
              ..._stepControllers.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 12, right: 8),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: entry.value,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Adım ${entry.key + 1}',
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_stepControllers.length > 1)
                        IconButton(
                          icon: Icon(Icons.remove_circle_outline,
                              color: AppTheme.errorColor, size: 20),
                          onPressed: () => setState(() {
                            _stepControllers[entry.key].dispose();
                            _stepControllers.removeAt(entry.key);
                          }),
                        ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 32),

              // Kaydet butonu
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white)
                      : Text(isEdit ? 'Güncelle' : 'Tarifi Ekle'),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onAdd}) {
    return Row(
      children: [
        Text(title,
            style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Ekle'),
        ),
      ],
    );
  }
}
