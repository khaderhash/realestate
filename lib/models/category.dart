class Category {
  final int id;
  final String name;
  final String slug;
  final String? icon;
  final String? description;
  final String createdAt;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.description,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      icon: json['icon'],
      description: json['description'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'icon': icon,
      'description': description,
      'created_at': createdAt,
    };
  }
}
