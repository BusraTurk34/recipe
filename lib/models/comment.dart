class Comment {
  final int id;
  final String userId;
  final String? username;
  final int recipeId;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.userId,
    this.username,
    required this.recipeId,
    required this.content,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    // Supabase will return the relationship as nested object if we join profiles
    final profile = json['profiles'];
    final username = profile != null ? profile['username'] as String? : null;

    return Comment(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      username: username,
      recipeId: json['recipe_id'] as int,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'recipe_id': recipeId,
      'content': content,
    };
  }
}
