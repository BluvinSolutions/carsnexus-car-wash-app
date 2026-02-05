import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' hide Category;

import 'package:voyzo/Network/api_service.dart';

import '../models/product.dart';
import '../models/category.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../models/wishlist_item.dart';
import '../models/order_detail_response.dart';
import '../models/simple_response.dart';
import '../models/blocked_cart_item.dart';
import '../models/product_detail.dart';

// Helper functions for safe JSON parsing
int? _toIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString());
}

double? _toDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

class MarketplaceProvider extends ChangeNotifier {
  final RestClient _api;

  MarketplaceProvider(this._api);

  // state
  bool isLoading = false;
  String? error;

  List<Product> products = [];
  List<Category> categories = [];
  List<int> wishlistProductIds = [];
  List<WishlistItem> wishlistItems = [];
  int cartCount = 0;

  // delivery options state
  bool isDeliveryLoading = false;
  List<CartItem> deliveryItems = [];
  List<BlockedCartItem> blockedItems = [];
  double deliverySubtotal = 0.0;

  // filters
  String search = '';
  int? selectedCategoryId;
  double? lat;
  double? lon;
  int? radiusKm = 10; // default radius

  // =====================================================
  //                 LOAD STORE (LISTINGS)
  // =====================================================

  Future<void> loadStore({bool showLoader = true}) async {
    try {
      if (showLoader) {
        isLoading = true;
        error = null;
        notifyListeners();
      }

      final res = await _api.getMarketplaceStore(
        lat,
        lon,
        radiusKm,
        (search.isNotEmpty) ? search : null,
        selectedCategoryId,
        null,
        null,
      );

      products = res.products;
      categories = res.categories;
      wishlistProductIds = res.wishlistProductIds;
      cartCount = res.cartCount;

      isLoading = false;
      notifyListeners();
    }
    catch (e) {
      isLoading = false;
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.error is SocketException) {
          error = "Network unreachable. Check your connection.";
        } else if (e.type == DioExceptionType.badResponse) {
          error = "Server error. Please try again later.";
        } else {
          error = "Unexpected error. Try again.";
        }
      } else if (e is SocketException) {
        error = "No internet connection.";
      } else {
        error = "Something went wrong. Try again.";
      }
      notifyListeners();
    }
  }

  // =====================================================
  //                      FILTERS
  // =====================================================

  void setSearch(String value) {
    search = value;
    // debounced at UI level; this just reloads
    loadStore();
  }

  void setCategory(int? id) {
    selectedCategoryId = id;
    loadStore();
  }

  /// Centralized location + radius update used by:
  /// - GPS auto detect
  /// - manual geocoding from TextField
  /// - Apply button (radius change)
  void setLocation({
    required double? newLat,
    required double? newLon,
    required int? newRadiusKm,
  }) {
    lat = newLat;
    lon = newLon;
    radiusKm = newRadiusKm ?? radiusKm;
    loadStore();
  }

  // =====================================================
  //                  WISHLIST TOGGLE
  // =====================================================

  Future<void> toggleWishlist(Product product) async {
    // Determine current state BEFORE optimistic update
    final wasWishlisted = wishlistProductIds.contains(product.id);

    try {
      // ========== OPTIMISTIC UI UPDATE ==========
      // Apply state change immediately for instant feedback
      if (wasWishlisted) {
        wishlistProductIds.remove(product.id);
        wishlistItems.removeWhere((w) => w.product.id == product.id);
      } else {
        wishlistProductIds.add(product.id);
        wishlistItems.add(
          WishlistItem(
            id: 0,
            product: product,
          ),
        );
      }
      notifyListeners(); // UI updates instantly

      // ========== BACKGROUND API CALL ==========
      // Call API async; don't await result for instant response
      final resp = await _api.marketplaceToggleWishlist({
        'product_id': product.id,
      });

      // Verify success; on failure, revert will happen in catch
      if (resp.status != 'success') {
        throw Exception('API returned non-success status');
      }
    } catch (e) {
      // ========== ERROR REVERT ==========
      // If API fails, revert the optimistic change
      if (kDebugMode) print('Toggle wishlist error: $e');

      if (wasWishlisted) {
        // Was wishlisted before, revert by adding back
        wishlistProductIds.add(product.id);
        wishlistItems.add(
          WishlistItem(
            id: 0,
            product: product,
          ),
        );
      } else {
        // Was not wishlisted before, revert by removing
        wishlistProductIds.remove(product.id);
        wishlistItems.removeWhere((w) => w.product.id == product.id);
      }
      notifyListeners(); // Notify UI to revert display
      rethrow; // Propagate error to caller for snackbar handling
    }
  }

  // =====================================================
  //                 ADD PRODUCT TO CART
  // =====================================================

  Future<void> addProductToCart(Product product, {int qty = 1}) async {
    try {
      final resp = await _api.marketplaceAddToCart({
        'product_id': product.id,
        'qty': qty,
      });

      if (resp.status == 'success') {
        cartCount += qty;
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Add to cart error: $e');
    }
  }

  // =====================================================
  //                    LOAD WISHLIST
  // =====================================================

  Future<void> loadWishlist() async {
    try {
      final resp = await _api.getMarketplaceWishlist();

      wishlistItems = resp.items;
      wishlistProductIds =
          wishlistItems.map((w) => w.product.id).toList();

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Load wishlist error: $e');
    }
  }

  // =====================================================
  //                      FETCH CART
  // =====================================================

  Future<List<CartItem>> fetchCart() async {
    try {
      final resp = await _api.getMarketplaceCart();
      deliverySubtotal = resp.subtotal;
      
      // Compute cartCount from items qty sum
      cartCount = resp.items.fold<int>(0, (sum, item) => sum + item.qty);
      notifyListeners();
      
      return resp.items;
    } catch (e) {
      if (kDebugMode) print('Fetch cart error: $e');
      return [];
    }
  }

  Future<void> loadDeliveryOptions(int addressId) async {
    try {
      isDeliveryLoading = true;
      notifyListeners();

      final resp = await _api.getMarketplaceDeliveryOptions(addressId);

      deliveryItems = resp.items;
      blockedItems = resp.blockedItems;
      deliverySubtotal = resp.subtotal;

      isDeliveryLoading = false;
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Load delivery options error: $e');
      debugPrint(stackTrace.toString());
      isDeliveryLoading = false;
      deliveryItems = [];
      blockedItems = [];
      notifyListeners();
    }
  }

  Future<void> removeCartItem(int cartItemId) async {
    try {
      // Find index instead of using firstWhere
      final index = deliveryItems.indexWhere((i) => i.id == cartItemId);

      // If found, get qty, otherwise default to 1
      final qtyToDecrement = index != -1 ? deliveryItems[index].qty : 1;

      final resp = await _api.marketplaceRemoveCartItem({
        'item_id': cartItemId,
      });

      if (resp.status == 'success') {
        cartCount = (cartCount - qtyToDecrement).clamp(0, double.infinity).toInt();

        if (index != -1) {
          deliveryItems.removeAt(index);
        }

        blockedItems.removeWhere((b) => b.cartItemId == cartItemId);

        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Remove cart item error: $e');
      rethrow;
    }
  }


  // =====================================================
  //                   UPDATE CART ITEM QTY
  // =====================================================

  Future<void> updateCartItemQty(int cartItemId, int newQty) async {
    try {
      await _api.marketplaceUpdateCart({
        'item_id': cartItemId,
        'qty': newQty,
      });
    } catch (e) {
      if (kDebugMode) print('Update cart qty error: $e');
      rethrow;
    }
  }

  // =====================================================
  //                      ORDERS
  // =====================================================

  bool isOrdersLoading = false;
  String? ordersError;
  List<OrderModel> orders = [];
  int ordersCurrentPage = 1;
  int ordersLastPage = 1;

  Future<void> loadOrders({int page = 1}) async {
    try {
      isOrdersLoading = true;
      ordersError = null;
      notifyListeners();

      final resp = await _api.getMarketplaceOrders(page);

      orders = resp.orders;
      ordersCurrentPage = resp.currentPage;
      ordersLastPage = resp.lastPage;

      isOrdersLoading = false;
      notifyListeners();
    } catch (e) {
      isOrdersLoading = false;
      ordersError = e.toString();
      notifyListeners();
    }
  }

  Future<List<OrderModel>> fetchOrders() async {
    try {
      final resp = await _api.getMarketplaceOrders(1);
      return resp.orders;
    } catch (e) {
      if (kDebugMode) print('Fetch orders error: $e');
      return [];
    }
  }

  Future<OrderDetail?> fetchOrderDetail(int orderId) async {
    final resp = await _api.getMarketplaceOrderDetails(orderId);
    return resp.order;
  }

  /// Fetch single product detail from API
  Future<ProductDetail?> fetchProductDetails(int id) async {
    try {
      final resp = await _api.getMarketplaceProduct(id);

      final root = resp.data;
      final data = root['data'];

      if (data == null || data['product'] == null) {
        if (kDebugMode) print("Product detail missing product field");
        return null;
      }

      final productJson = Map<String, dynamic>.from(data['product']);

      // Inject extra fields needed by ProductDetail model
      productJson['gallery'] = data['gallery'];
      productJson['in_wishlist'] = data['inWishlist'];
      productJson['cart_qty'] = data['inCartQty'];

      if (data['shipping'] != null) {
        productJson['shipping_info'] =
        "Delivery in ${data['shipping']['delivery_time_days']} days";
      }

      if (data['refund_policy'] != null) {
        productJson['refund_policy'] =
        data['refund_policy']['note'];
      }

      return ProductDetail.fromJson(productJson);
    } catch (e) {
      if (kDebugMode) print("Product detail fetch error: $e");
      return null;
    }
  }



  Future<SimpleResponse?> cancelOrder(int orderId, {String? message}) async {
    try {
      final resp = await _api.cancelMarketplaceOrder(orderId, {
        'message': message ?? 'Order cancellation requested from mobile app',
      });
      return resp;
    } catch (e) {
      if (kDebugMode) {
        print('Cancel order error: $e');
      }
      return null;
    }
  }

  // =====================================================
  //                 REFRESH TRIGGERS
  // =====================================================

  /// Refresh marketplace listings without blocking UI loader
  Future<void> refreshStore() async {
    await loadStore(showLoader: false);
  }

  /// Refresh wishlist items and ids
  Future<void> refreshWishlist() async {
    await loadWishlist();
  }

  /// Refresh cart items + subtotal + cartCount
  Future<void> refreshCart() async {
    try {
      final items = await fetchCart();

      // Handle qty changes and removed items
      for (final newItem in items) {
        final existingIndex = deliveryItems.indexWhere((i) => i.id == newItem.id);
        
        if (existingIndex != -1) {
          final existing = deliveryItems[existingIndex];
          if (existing.qty != newItem.qty) {
            // Qty changed server-side - update locally
            deliveryItems[existingIndex] = newItem;
          }
        }
      }

      // Remove items that disappeared from server
      deliveryItems.removeWhere(
        (old) => !items.any((srv) => srv.id == old.id),
      );

      // Sync deliveryItems with server response
      deliveryItems = items;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Refresh cart error: $e');
      rethrow;
    }
  }
}
