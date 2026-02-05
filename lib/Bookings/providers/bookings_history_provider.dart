import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:voyzo/Profile/models/booking_response.dart';

import '../../Network/api_service.dart';

// PHASE 3.3: Per-tab loading state enum
enum LoadingState { idle, loading, success, error }

class BookingHistoryProvider extends ChangeNotifier {
  // PHASE 3.3: Keep global loading for backward compatibility (deprecated)
  bool bookingLoading = false;

  // PHASE 3.3: Per-tab loading states
  late Map<String, LoadingState> loadState = {
    'pending': LoadingState.idle,
    'current': LoadingState.idle,
    'complete': LoadingState.idle,
    'cancel': LoadingState.idle,
  };

  // PHASE 3.4: Client-side cache for each status
  final Map<String, List<BookingStatus>> cache = {
    'pending': [],
    'current': [],
    'complete': [],
    'cancel': [],
  };

  // PHASE 3.4: Track when each status was last loaded
  final Map<String, DateTime?> lastLoadedAt = {
    'pending': null,
    'current': null,
    'complete': null,
    'cancel': null,
  };

  // PHASE 3.4: Cache freshness policy (5 minutes default)
  final Duration ttl = Duration(minutes: 5);

  List<BookingStatus> pendingList = [];
  List<BookingStatus> currentList = [];
  List<BookingStatus> completeList = [];
  List<BookingStatus> cancelList = [];

  // PHASE 3.4: Helper to check if cache is fresh
  bool _isCacheFresh(String status) {
    final lastLoad = lastLoadedAt[status];
    if (lastLoad == null) return false;
    return DateTime.now().difference(lastLoad) < ttl;
  }

  // PHASE 3.4: Helper to assign cached data to list variables
  void _assignCachedDataToLists(String status) {
    final cachedData = cache[status] ?? [];
    switch (status) {
      case 'pending':
        pendingList = List.from(cachedData);
        break;
      case 'current':
        currentList = List.from(cachedData);
        break;
      case 'complete':
        completeList = List.from(cachedData);
        break;
      case 'cancel':
        cancelList = List.from(cachedData);
        break;
    }
  }

  // PHASE 3.4: Helper to cache fetched data
  void _updateCache(String status, List<BookingStatus> data) {
    cache[status] = List.from(data);
    lastLoadedAt[status] = DateTime.now();
  }

  Future<BaseModel<BookingResponse>> loadBookings() async {
    BookingResponse? response;
    try {
      // PHASE 3.4: Check cache freshness for each status
      List<String> statuses = ['pending', 'current', 'complete', 'cancel'];
      bool allCacheFresh = statuses.every(_isCacheFresh);

      if (allCacheFresh) {
        // All caches are fresh, use them immediately
        for (String status in statuses) {
          _assignCachedDataToLists(status);
          loadState[status] = LoadingState.success;
        }
        notifyListeners();
        return BaseModel()..data = response;
      }

      // PHASE 3.3: Set all tabs to loading
      bookingLoading = true;
      loadState['pending'] = LoadingState.loading;
      loadState['current'] = LoadingState.loading;
      loadState['complete'] = LoadingState.loading;
      loadState['cancel'] = LoadingState.loading;
      notifyListeners();

      pendingList.clear();
      currentList.clear();
      completeList.clear();
      cancelList.clear();

      final dio = DioClient().create();
      response = await RestClient(dio).getBookingList();

      if (response.success == true && response.data != null) {
        final waitList = response.data!.wait ?? [];
        final currentListData = response.data!.current ?? [];
        final completeListData = response.data!.complete ?? [];
        final cancelListData = response.data!.cancel ?? [];

        pendingList.addAll(waitList);
        currentList.addAll(currentListData);
        completeList.addAll(completeListData);
        cancelList.addAll(cancelListData);

        // PHASE 3.4: Update all caches with fresh data
        _updateCache('pending', waitList);
        _updateCache('current', currentListData);
        _updateCache('complete', completeListData);
        _updateCache('cancel', cancelListData);

        // PHASE 3.3: Set each tab to success
        loadState['pending'] = LoadingState.success;
        loadState['current'] = LoadingState.success;
        loadState['complete'] = LoadingState.success;
        loadState['cancel'] = LoadingState.success;
      }

      bookingLoading = false;
      notifyListeners();
    } catch (error) {
      // PHASE 3.4: On error, try to use cache for any status with cached data
      List<String> statuses = ['pending', 'current', 'complete', 'cancel'];
      bool anyCacheAvailable = statuses.any((s) => cache[s]!.isNotEmpty);

      if (anyCacheAvailable) {
        for (String status in statuses) {
          if (cache[status]!.isNotEmpty) {
            _assignCachedDataToLists(status);
            loadState[status] = LoadingState.success;
          }
        }
        notifyListeners();
        return BaseModel()..data = response;
      }

      // PHASE 3.3: Set all tabs to error
      bookingLoading = false;
      loadState['pending'] = LoadingState.error;
      loadState['current'] = LoadingState.error;
      loadState['complete'] = LoadingState.error;
      loadState['cancel'] = LoadingState.error;
      notifyListeners();

      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()
        ..error = ServerError.withError(
          error: DioException(requestOptions: RequestOptions(path: '')),
        );
    }

    return BaseModel()..data = response;
  }

  // PHASE 3.3: Per-tab refresh method
  Future<BaseModel<BookingResponse>> loadBookingsForStatus(String status) async {
    BookingResponse? response;
    try {
      // PHASE 3.4: Check if cache is fresh
      if (_isCacheFresh(status)) {
        // Use cached data immediately
        _assignCachedDataToLists(status);
        loadState[status] = LoadingState.success;
        notifyListeners();
        return BaseModel()..data = response;
      }

      // Cache is stale or missing, fetch from network
      loadState[status] = LoadingState.loading;
      notifyListeners();

      final dio = DioClient().create();
      response = await RestClient(dio).getBookingList();

      if (response.success == true && response.data != null) {
        // Update only the specific tab list
        List<BookingStatus> fetchedData = [];
        switch (status) {
          case 'pending':
            fetchedData = response.data!.wait ?? [];
            pendingList.clear();
            pendingList.addAll(fetchedData);
            break;
          case 'current':
            fetchedData = response.data!.current ?? [];
            currentList.clear();
            currentList.addAll(fetchedData);
            break;
          case 'complete':
            fetchedData = response.data!.complete ?? [];
            completeList.clear();
            completeList.addAll(fetchedData);
            break;
          case 'cancel':
            fetchedData = response.data!.cancel ?? [];
            cancelList.clear();
            cancelList.addAll(fetchedData);
            break;
        }

        // PHASE 3.4: Update cache with fresh data
        _updateCache(status, fetchedData);
        loadState[status] = LoadingState.success;
      }

      notifyListeners();
    } catch (error) {
      // PHASE 3.4: On error, try to use stale cache if available
      if (cache[status]!.isNotEmpty) {
        _assignCachedDataToLists(status);
        loadState[status] = LoadingState.success;
        notifyListeners();
        return BaseModel()..data = response;
      }

      loadState[status] = LoadingState.error;
      notifyListeners();

      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()
        ..error = ServerError.withError(
          error: DioException(requestOptions: RequestOptions(path: '')),
        );
    }

    return BaseModel()..data = response;
  }
}
