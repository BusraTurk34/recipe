class Recipe {
  final int id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final String imageUrl;
  final int? categoryId;
  final double avgRating;
  final int ratingCount;
  final int prepTimeMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // İlişkili veri
  final String? categoryName;

  Recipe({
    required this.id,
    required this.title,
    this.description = '',
    this.ingredients = const [],
    this.steps = const [],
    this.imageUrl = '',
    this.categoryId,
    this.avgRating = 0,
    this.ratingCount = 0,
    this.prepTimeMinutes = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.categoryName,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // ingredients ve steps alanları PostgreSQL text[] olarak geliyor
    List<String> parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }

    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      ingredients: parseList(json['ingredients']),
      steps: parseList(json['steps']),
      imageUrl: (json['image_url'] as String?) ?? '',
      categoryId: json['category_id'] as int?,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (json['rating_count'] as int?) ?? 0,
      prepTimeMinutes: (json['prep_time_minutes'] as int?) ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      categoryName: json['categories'] != null
          ? (json['categories'] as Map<String, dynamic>)['name'] as String?
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'ingredients': ingredients,
      'steps': steps,
      'image_url': imageUrl,
      'category_id': categoryId,
      'prep_time_minutes': prepTimeMinutes,
    };
  }

  Recipe copyWith({
    int? id,
    String? title,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    String? imageUrl,
    int? categoryId,
    double? avgRating,
    int? ratingCount,
    int? prepTimeMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? categoryName,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      avgRating: avgRating ?? this.avgRating,
      ratingCount: ratingCount ?? this.ratingCount,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
    );
  }
}
