import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/dio_client.dart';
import '../../shared/models/category.dart';
import '../../shared/models/listing.dart';

/// ListingsRepository — read/write access to the listings API.
class ListingsRepository {
  ListingsRepository(this._api);
  final ApiClient _api;

  Future<List<Category>> fetchCategories() async {
    final r = await _api.get<Map<String, dynamic>>('/api/categories');
    final items = (r.data!['items'] as List<dynamic>)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
    return items;
  }

  Future<ListingsPage> search({
    String? q,
    String? categorySlug,
    String? city,
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int limit = 20,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};
    if (q != null && q.isNotEmpty) query['q'] = q;
    if (categorySlug != null && categorySlug.isNotEmpty) {
      query['category'] = categorySlug;
    }
    if (city != null && city.isNotEmpty) query['city'] = city;
    if (minPrice != null) query['min_price'] = minPrice;
    if (maxPrice != null) query['max_price'] = maxPrice;

    final r = await _api.get<Map<String, dynamic>>('/api/listings', query: query);
    return ListingsPage.fromJson(r.data!);
  }

  Future<Listing> getById(String id) async {
    final r = await _api.get<Map<String, dynamic>>('/api/listings/$id');
    return Listing.fromJson(r.data!);
  }

  Future<List<Listing>> myListings() async {
    final r = await _api.get<Map<String, dynamic>>('/api/users/me/listings');
    return (r.data!['items'] as List<dynamic>)
        .map((e) => Listing.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Listing> create({
    required String categoryId,
    required String title,
    required String description,
    required double price,
    String? city,
    String? postalCode,
  }) async {
    final fields = <String, dynamic>{
      'category_id': categoryId,
      'title': title,
      'description': description,
      'price': price,
    };
    if (city != null) fields['city'] = city;
    if (postalCode != null) fields['postal_code'] = postalCode;

    final r = await _api.postMultipart<Map<String, dynamic>>(
      '/api/listings',
      fields: fields,
    );
    return Listing.fromJson(r.data!);
  }

  Future<void> delete(String id) async {
    await _api.delete('/api/listings/$id');
  }
}

// ── Riverpod providers ─────────────────────────────────────────

final listingsRepositoryProvider = Provider<ListingsRepository>((ref) {
  return ListingsRepository(ref.watch(apiClientProvider));
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(listingsRepositoryProvider).fetchCategories();
});

final listingsQueryProvider =
    StateProvider<ListingsQuery>((ref) => const ListingsQuery());

class ListingsQuery {
  const ListingsQuery({
    this.q,
    this.categorySlug,
    this.city,
    this.minPrice,
    this.maxPrice,
    this.page = 1,
  });

  final String? q;
  final String? categorySlug;
  final String? city;
  final double? minPrice;
  final double? maxPrice;
  final int page;

  ListingsQuery copyWith({
    String? q,
    String? categorySlug,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? page,
    bool clearCategory = false,
    bool clearCity = false,
  }) =>
      ListingsQuery(
        q: q ?? this.q,
        categorySlug: clearCategory ? null : (categorySlug ?? this.categorySlug),
        city: clearCity ? null : (city ?? this.city),
        minPrice: minPrice ?? this.minPrice,
        maxPrice: maxPrice ?? this.maxPrice,
        page: page ?? this.page,
      );

  bool get isEmpty =>
      (q == null || q!.isEmpty) &&
      categorySlug == null &&
      city == null &&
      minPrice == null &&
      maxPrice == null;
}

final listingsResultsProvider = FutureProvider<ListingsPage>((ref) async {
  final query = ref.watch(listingsQueryProvider);
  return ref.watch(listingsRepositoryProvider).search(
        q: query.q,
        categorySlug: query.categorySlug,
        city: query.city,
        minPrice: query.minPrice,
        maxPrice: query.maxPrice,
        page: query.page,
      );
});

final myListingsProvider = FutureProvider<List<Listing>>((ref) async {
  return ref.watch(listingsRepositoryProvider).myListings();
});
