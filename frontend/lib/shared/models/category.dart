/// Category — see `/api/categories`.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
  });
  final String id;
  final String name;
  final String slug;
  final String? icon;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as String,
        name: j['name'] as String,
        slug: j['slug'] as String,
        icon: j['icon'] as String?,
      );
}
