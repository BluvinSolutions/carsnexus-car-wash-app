import 'package:flutter/foundation.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_list_response.dart';

class LocationShopProvider extends ChangeNotifier {
  final RestClient _apiService;

  LocationShopProvider(this._apiService);

  List<BestShops> nearbyShops = [];
  bool isLoading = false;
  String? error;

  double? lastRequestLat;
  double? lastRequestLng;
  double? lastRequestRadius;
  int? lastRequestCategoryId;

  Future<void> fetchNearbyShops({
    required double latitude,
    required double longitude,
    double radius = 10,
    int? categoryId,
  }) async {
    // PHASE 4: Skip API call if parameters unchanged (cache optimization)
    if (lastRequestLat == latitude &&
        lastRequestLng == longitude &&
        lastRequestRadius == radius &&
        lastRequestCategoryId == categoryId &&
        nearbyShops.isNotEmpty) {
      // Same request as last time with cached results; skip API call
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    lastRequestLat = latitude;
    lastRequestLng = longitude;
    lastRequestRadius = radius;
    lastRequestCategoryId = categoryId;

    try {
      final ShopListResponse response = await _apiService.getShopsWithLocation(
        latitude,
        longitude,
        radius,
        categoryId,
      );

      if (response.success == true && response.data != null) {
        nearbyShops = response.data!;
      } else {
        nearbyShops = [];
        error = response.msg ?? 'Failed to load nearby shops';
      }
    } catch (e) {
      nearbyShops = [];
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
