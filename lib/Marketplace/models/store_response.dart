import 'product.dart';
import 'category.dart';

class StoreResponse {
  final List<Product> products;
  final List<Category> categories;
  final List<int> wishlistProductIds;
  final int cartCount;

  StoreResponse({
    required this.products,
    required this.categories,
    required this.wishlistProductIds,
    required this.cartCount,
  });

  factory StoreResponse.fromJson(Map<String, dynamic> json) {
    // top-level: { status, code, data, errors, message }
    final rawData = json['data'];
    final data = rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};

    // ---------- PRODUCTS ----------
    final rawProducts = data['products'];
    List<dynamic> productsListDynamic = const [];

    if (rawProducts is Map) {
      final innerData = rawProducts['data'];
      if (innerData is List) {
        productsListDynamic = innerData;
      }
    } else if (rawProducts is List) {
      // fallback if backend ever sends plain list
      productsListDynamic = rawProducts;
    }

    final products = productsListDynamic
        .whereType<Map<String, dynamic>>()
        .map((e) => Product.fromJson(e))
        .toList();

    // ---------- CATEGORIES ----------
    final rawCategories = data['categories'];
    List<dynamic> categoriesListDynamic = const [];

    if (rawCategories is List) {
      categoriesListDynamic = rawCategories;
    }

    final categories = categoriesListDynamic
        .whereType<Map<String, dynamic>>()
        .map((e) => Category.fromJson(e))
        .toList();

    // ---------- WISHLIST ----------
    final rawWishlist = data['wishlist'];
    final wishlistProductIds = <int>[];

    if (rawWishlist is List) {
      for (final item in rawWishlist) {
        final id = int.tryParse(item.toString());
        if (id != null) {
          wishlistProductIds.add(id);
        }
      }
    }

    // ---------- CART COUNT ----------
    final rawCartCount = data['cartCount'];
    final cartCount = int.tryParse(rawCartCount?.toString() ?? '0') ?? 0;

    return StoreResponse(
      products: products,
      categories: categories,
      wishlistProductIds: wishlistProductIds,
      cartCount: cartCount,
    );
  }
}
