import 'package:flutter/material.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/HomeAndOrder/model/recently_viewed_response.dart';

class RecentlyViewedProvider extends ChangeNotifier {
  List<RecentlyViewedItem> items = [];
  bool loading = false;

  Future<void> fetchRecentlyViewed() async {
    try {
      loading = true;
      notifyListeners();
      final response = await RestClient(DioClient().create()).getRecentlyViewed();
      items = response.data ?? [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addRecentlyViewed(int shopId) async {
    try {
      await RestClient(DioClient().create()).addRecentlyViewed({"shop_id": shopId});
      fetchRecentlyViewed();
    } catch (_) {}
  }

  Future<void> deleteRecentlyViewed(int id) async {
    await RestClient(DioClient().create()).deleteRecentlyViewed(id);
    fetchRecentlyViewed();
  }
}
