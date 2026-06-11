import 'category.dart';
import 'user.dart';

class ListingImage {
  const ListingImage({required this.id, required this.url});
  final String id;
  final String url;

  factory ListingImage.fromJson(Map<String, dynamic> j) => ListingImage(
        id: j['id'] as String,
        url: j['url'] as String,
      );
}

class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.city,
    this.postalCode,
    this.category,
    this.user,
    this.images = const [],
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final String status;
  final String createdAt;
  final String? city;
  final String? postalCode;
  final Category? category;
  final AppUser? user;
  final List<ListingImage> images;

  String? get coverImage => images.isEmpty ? null : images.first.url;

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String? ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        currency: (j['currency'] as String?) ?? 'EUR',
        status: (j['status'] as String?) ?? 'active',
        createdAt: (j['created_at'] as String?) ?? '',
        city: j['city'] as String?,
        postalCode: j['postal_code'] as String?,
        category: j['category'] != null
            ? Category.fromJson(j['category'] as Map<String, dynamic>)
            : null,
        user: j['user'] != null
            ? AppUser.fromJson(j['user'] as Map<String, dynamic>)
            : null,
        images: (j['images'] as List<dynamic>? ?? [])
            .map((e) => ListingImage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ListingsPage {
  const ListingsPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });
  final List<Listing> items;
  final int page;
  final int limit;
  final int total;

  factory ListingsPage.fromJson(Map<String, dynamic> j) => ListingsPage(
        items: (j['items'] as List<dynamic>)
            .map((e) => Listing.fromJson(e as Map<String, dynamic>))
            .toList(),
        page: (j['page'] as num?)?.toInt() ?? 1,
        limit: (j['limit'] as num?)?.toInt() ?? 20,
        total: (j['total'] as num?)?.toInt() ?? 0,
      );
}
