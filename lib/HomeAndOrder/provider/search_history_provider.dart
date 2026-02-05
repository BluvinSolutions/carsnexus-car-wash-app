import 'package:flutter/material.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/HomeAndOrder/model/search_history_response.dart';

class SearchHistoryProvider extends ChangeNotifier {
  List<SearchHistoryItem> history = [];
  bool loading = false;

  Future<void> fetchHistory() async {
    try {
      loading = true;
      notifyListeners();
      final response = await RestClient(DioClient().create()).getSearchHistory();
      history.clear();
      if (response.success == true && response.data != null) {
        history.addAll(response.data!.take(4));
      }
    } catch (error) {
      debugPrint('Error fetching search history: $error');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> saveHistory(String query) async {
    if (query.trim().isEmpty) return;
    try {
      await RestClient(DioClient().create()).postSearchHistory({
        "search_query": query.trim(),
      });
      // After successful save, re-fetch to update UI
      await fetchHistory();
    } catch (error) {
      debugPrint('Error saving search history: $error');
    }
  }

  Future<void> deleteHistory(int id) async {
    try {
      await RestClient(DioClient().create()).deleteSingleSearchHistory(id);
      await fetchHistory();
    } catch (error) {
      debugPrint('Error deleting search history: $error');
    }
  }

  Future<void> clearHistory() async {
    try {
      await RestClient(DioClient().create()).clearSearchHistory();
      await fetchHistory();
    } catch (error) {
      debugPrint('Error clearing search history: $error');
    }
  }
}
