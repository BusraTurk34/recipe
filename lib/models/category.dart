class Category {
  final int id;
  final String name;
  final String iconName;

  Category({
    required this.id,
    required this.name,
    this.iconName = 'restaurant',
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      iconName: (json['icon_name'] as String?) ?? 'restaurant',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon_name': iconName,
    };
  }
}
