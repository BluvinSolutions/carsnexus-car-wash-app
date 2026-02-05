import 'package:voyzo/HomeAndOrder/model/book_slot_response.dart';
import 'package:voyzo/HomeAndOrder/model/category_response.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_count_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_details_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_list_response.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class ShopServicesProvider extends ChangeNotifier {
  List<Services> services = [];
  List<PopularServices> popularServiceCenter = [];
  List<BestShops> bestShops = [];
  List<Services> searchServices = [];
  List<BestShops> searchBestShops = [];

  // NEW: Static radius filter for location-based search
  double _radiusKm = 5.0;
  double get radiusKm => _radiusKm;
  
  // NEW: Snap to static radius options: 5km, 10km, 15km, 20km
  final List<double> staticRadiusOptions = [5.0, 10.0, 15.0, 20.0];
  
  // NEW: Set radius and notify listeners
  // PHASE 5: Radius is managed centrally; screens call LocationShopProvider.fetchNearbyShops after calling this
  void setRadius(double newRadius) {
    if (staticRadiusOptions.contains(newRadius)) {
      if (newRadius != _radiusKm) {
        _radiusKm = newRadius;
        // PERF FIX START
        notifyListeners();
        // PERF FIX END
      }
      // Note: Screens (AddNewAddressScreen, ShopListScreen) must call
      // LocationShopProvider.fetchNearbyShops() with updated radius after this
    }
  }

  //*   GET List Of All Shops
  bool loading = false;
  List<BestShops> shopList = [];

  Future<BaseModel<ShopListResponse>> getListOfShops() async {
    ShopListResponse response;
    try {
      response = await RestClient(DioClient().create()).getShopList();
      if (response.success == true) {
        shopList.clear();
        if (response.data != null) {
          shopList.addAll(response.data!);
        }
      }
      loading = false;
      notifyListeners();
    } catch (error) {
      loading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  onSearchTextChanged(String text) async {
    searchServices.clear();
    searchBestShops.clear();
    for (int i = 0; i < services.length; i++) {
      Services data = services[i];
      if (data.name.toString().toLowerCase().contains(text.toLowerCase())) {
        searchServices.add(data);
      }
    }
    for (int i = 0; i < bestShops.length; i++) {
      BestShops data = bestShops[i];
      if (data.name.toString().toLowerCase().contains(text.toLowerCase()) ||
          data.address.toString().toLowerCase().contains(text.toLowerCase())) {
        searchBestShops.add(data);
      }
    }
    notifyListeners();
  }

  //*   GET Shop Details
  ShopDetailsData? shopDetails;
  bool shopLoading = false;

  Future<BaseModel<ShopDetails>> getShop(int id) async {
    ShopDetails response;
    try {
      shopDetails = null;
      response = await RestClient(DioClient().create()).getShopDetails(id);
      if (response.success == true) {
        if (response.data != null) {
          shopDetails = response.data!;
        }
      }
      shopLoading = false;
      notifyListeners();
    } catch (error) {
      shopLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET Shop Details
  ShopCountResponseData? shopInfo;
  bool shopCountLoading = false;

  Future<BaseModel<ShopCountResponse>> getShopCount() async {
    ShopCountResponse response;
    try {
      shopInfo = null;
      response = await RestClient(DioClient().create()).shopCounting();
      if (response.success == true) {
        if (response.data != null) {
          shopInfo = response.data!;
        }
      }
      shopCountLoading = false;
      notifyListeners();
    } catch (error) {
      shopCountLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET HOME SCREEN
  bool homeScreenLoading = false;

  Future<BaseModel<HomeScreenResponse>> homeScreen() async {
    HomeScreenResponse response;
    try {
      response = await RestClient(DioClient().create()).getHomeScreen();
      if (response.success == true) {
        if (response.data != null) {
          services.clear();
          popularServiceCenter.clear();
          bestShops.clear();

          services.addAll(response.data!.category!);
          popularServiceCenter.addAll(response.data!.popular!);
          bestShops.addAll(response.data!.best!);
        }
      }
      homeScreenLoading = false;
      notifyListeners();
    } catch (error) {
      homeScreenLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET SERVICE DETAILS
  bool serviceDetailsLoading = false;
  List<BestShops> serviceShopList = [];

  Future<BaseModel<CategoryResponse>> showService(int id) async {
    CategoryResponse response;
    try {
      response = await RestClient(DioClient().create()).getServiceDetails(id);
      serviceShopList.clear();
      if (response.success == true) {
        if (response.data != null) {
          serviceShopList.addAll(response.data!);
        }
      }
      serviceDetailsLoading = false;
      notifyListeners();
    } catch (error) {
      serviceDetailsLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   BOOK LOADING
  bool bookingLoading = false;

  Future<BaseModel<BookSlot>> bookSlot(Map<String, dynamic> body) async {
    BookSlot response;
    try {
      bookingLoading = true;
      notifyListeners();
      if (kDebugMode) {
        print(body);
      }
      response = await RestClient(DioClient().create()).booking(body);
      if (response.success == true) {
        if (kDebugMode) {
          print('DONE');
        }
      }
      bookingLoading = false;
      notifyListeners();
    } catch (error) {
      bookingLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //* Marketplace: GET shops with filtering (search + radius)
  Future<BaseModel<ShopListResponse>> getShopsForMarketplace({
    String? searchQuery,
    double? radiusKm,
  }) async {
    ShopListResponse response;
    try {
      loading = true;
      notifyListeners();
      
      // Perform API call with optional parameters
      response = await RestClient(DioClient().create()).getShopList();
      
      if (response.success == true) {
        shopList.clear();
        if (response.data != null) {
          // Apply client-side filtering if search is provided
          List<BestShops> filteredList = response.data!.toList();
          
          if (searchQuery != null && searchQuery.isNotEmpty) {
            filteredList = filteredList
                .where((shop) =>
                    (shop.name?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
                    (shop.address?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false))
                .toList();
          }
          
          // TODO: Apply radius filtering when distance data is available
          // if (radiusKm != null) {
          //   filteredList = filteredList
          //       .where((shop) => (shop.distance ?? double.infinity) <= radiusKm)
          //       .toList();
          // }
          
          shopList.addAll(filteredList);
        }
      }
      loading = false;
      notifyListeners();
    } catch (error) {
      loading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }
}
