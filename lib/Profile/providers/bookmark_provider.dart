import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';
import '../models/bookmark_model.dart';

class BookmarkProvider extends ChangeNotifier {
  final RestClient client;

  BookmarkProvider(this.client);

  // === State ===
  List<BookmarkModel> bookmarks = [];
  Map<int, bool> bookmarkStatus = {};  // Cache: shopId -> isBookmarked
  bool fetchLoading = false;
  final Map<int, bool> toggleLoading = {};  // Per-shop toggle loading state
  String? lastError;

  /// Fetch all bookmarks from backend
  /// Parses list and updates cache
  Future<BaseModel<List<BookmarkModel>>> fetchBookmarks() async {
    fetchLoading = true;
    notifyListeners();
    try {
      final dio = DioClient().create();
      final response = await RestClient(dio).getBookmarksList();

      final success = response.success ?? false;
      final dataList = response.data ?? [];

      if (success && dataList.isNotEmpty) {
        bookmarks = dataList
            .map((item) => BookmarkModel.fromJson({
              'id': item.id,
              'shop_id': item.shop_id,
              'shop': item.shop,
              'name': item.name,
              'address': item.address,
              'image': item.image,
            }))
            .toList();

        // Update status cache for fast lookups
        bookmarkStatus.clear();
        for (var bm in bookmarks) {
          bookmarkStatus[bm.shopId] = true;
        }

        lastError = null;
      } else {
        bookmarks = [];
        lastError = 'Failed to fetch bookmarks';
      }

      fetchLoading = false;
      notifyListeners();
      return BaseModel()..data = bookmarks;
    } catch (error) {
      fetchLoading = false;
      bookmarks = [];
      lastError = error.toString();
      notifyListeners();

      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      } else {
        return BaseModel()
          ..error = ServerError.withError(
            error: DioException(requestOptions: RequestOptions(path: '')),
          );
      }
    }
  }

  /// Check if a shop is bookmarked (calls backend to verify)
  /// Updates bookmarkStatus cache
  Future<bool> checkBookmark(int shopId) async {
    try {
      final dio = DioClient().create();
      final response = await RestClient(dio).checkBookmarkStatus(shopId);

      final success = response.success ?? false;
      if (success) {
        final isBookmarked = response.bookmarked ?? false;
        bookmarkStatus[shopId] = isBookmarked;
        return isBookmarked;
      }

      // Fallback to cached value
      return bookmarkStatus[shopId] ?? false;
    } catch (error) {
      if (kDebugMode) debugPrint('checkBookmark error: $error');
      // Return cached value on error
      return bookmarkStatus[shopId] ?? false;
    }
  }

  /// Toggle bookmark for a shop
  /// Performs optimistic update, syncs with backend, re-fetches list
  Future<BaseModel<bool>> toggleBookmark(int shopId) async {
    // Store previous state for rollback
    final wasPreviouslyBookmarked = bookmarkStatus[shopId] ?? false;

    // Optimistic UI update
    bookmarkStatus[shopId] = !wasPreviouslyBookmarked;
    toggleLoading[shopId] = true;
    notifyListeners();

    try {
      final dio = DioClient().create();
      final response = await RestClient(dio).toggleBookmark({
        'shop_id': shopId,
      });

      final success = response.success ?? false;
      if (success) {
        // Re-fetch list to ensure consistency with backend
        await fetchBookmarks();

        toggleLoading[shopId] = false;
        lastError = null;
        notifyListeners();
        final bookmarked = response.bookmarked ?? false;
        return BaseModel()..data = bookmarked;
      } else {
        // Rollback optimistic update on failure
        bookmarkStatus[shopId] = wasPreviouslyBookmarked;
        toggleLoading[shopId] = false;
        lastError = 'Toggle failed';
        notifyListeners();

        if (kDebugMode) {
          debugPrint('Toggle failed');
        }

        return BaseModel()
          ..error = ServerError.withError(
            error: DioException(
              requestOptions: RequestOptions(path: ''),
              message: 'Failed to toggle bookmark',
            ),
          );
      }
    } catch (error) {
      // Rollback on error
      bookmarkStatus[shopId] = wasPreviouslyBookmarked;
      toggleLoading[shopId] = false;
      lastError = error.toString();
      notifyListeners();

      if (kDebugMode) debugPrint('toggleBookmark error: $error');

      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      } else {
        return BaseModel()
          ..error = ServerError.withError(
            error: DioException(requestOptions: RequestOptions(path: '')),
          );
      }
    }
  }

  /// Check if a shop is bookmarked (hybrid: cache first, then backend)
  /// Fast for UI, accurate with eventual consistency
  Future<bool> isBookmarked(int shopId) async {
    // Check cache first (fast)
    if (bookmarkStatus.containsKey(shopId)) {
      return bookmarkStatus[shopId]!;
    }

    // If list is empty, fetch from backend
    if (bookmarks.isEmpty) {
      await fetchBookmarks();
    }

    // Return cached value or false
    return bookmarkStatus[shopId] ?? false;
  }

  /// Check if currently loading any bookmarks
  bool get isAnyLoading => fetchLoading || toggleLoading.values.any((v) => v);
}

