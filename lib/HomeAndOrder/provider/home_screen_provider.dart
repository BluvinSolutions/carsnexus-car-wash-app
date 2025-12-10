import 'package:voyzo/HomeAndOrder/model/add_address_response.dart';
import 'package:voyzo/HomeAndOrder/model/address_list_response.dart';
import 'package:voyzo/HomeAndOrder/model/package_details_response.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dio/dio.dart';

class HomeScreenProvider extends ChangeNotifier {
  //*   GET Package Details
  bool packageLoading = false;
  PackageDetailsResponseData? packageData;

  //*   Location Properties (Device Current Location)
  double? currentLatitude;
  double? currentLongitude;
  String? currentCountry;
  String? currentCity;
  String? currentAddressLine;

  Future<BaseModel<PackageDetailsResponse>> showPackageDetails(int id) async {
    PackageDetailsResponse response;
    try {
      packageData = null;
      response = await RestClient(DioClient().create()).getPackageDetails(id);
      if (response.success == true) {
        if (response.data != null) {
          packageData = response.data!;
        }
      }
      packageLoading = false;
      notifyListeners();
    } catch (error) {
      packageLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET List Of Address
  bool addressLoading = false;
  List<AddressListData> addressList = [];
  AddressListData? selectedAddress;

  Future<BaseModel<AddressListResponse>> showAddress() async {
    AddressListResponse response;
    try {
      addressLoading = true;
      // notifyListeners();
      response = await RestClient(DioClient().create()).showAddressList();
      if (response.success == true) {
        addressList.clear();
        if (response.data != null) {
          addressList.addAll(response.data!);
        }
      }
      addressLoading = false;
      notifyListeners();
    } catch (error) {
      addressLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   Add Address
  bool addAddressLoading = false;

  Future<BaseModel<AddAddressResponse>> addAddressInList(
      BuildContext context, Map<String, dynamic> body) async {
    AddAddressResponse response;
    try {
      addAddressLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).addAddress(body);
        if (response.success == true) {
        Fluttertoast.showToast(msg: response.msg!);
        addressList.add(response.data!);
        if (context.mounted) Navigator.pop(context, true);
      }
      addAddressLoading = false;
      notifyListeners();
    } catch (error) {
      addAddressLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   Get Current Address String
  String get currentAddressLabel {
    if (selectedAddress != null) {
      return selectedAddress!.line1 ?? 'Select address';
    }
    return 'Select address';
  }

  String get currentAddressSubtitle {
    if (selectedAddress != null) {
      String address = '';
      if (selectedAddress!.line1 != null && selectedAddress!.line1!.isNotEmpty) {
        address += selectedAddress!.line1!;
      }
      if (selectedAddress!.city != null && selectedAddress!.city!.isNotEmpty) {
        if (address.isNotEmpty) {
          address += ', ${selectedAddress!.city!}';
        } else {
          address = selectedAddress!.city!;
        }
      }
      return address.isNotEmpty ? address : 'No address details';
    }
    return 'Select address';
  }

  String get currentAddressType {
    if (selectedAddress != null && selectedAddress!.type != null) {
      switch (selectedAddress!.type) {
        case 1:
          return 'Home';
        case 2:
          return 'Office';
        case 3:
          return 'Other';
        default:
          return 'Home';
      }
    }
    return 'Home';
  }

  //*   Update Location from Device (used by AddAddressScreen)
  Future<void> updateLocationFromAddressData({
    required double latitude,
    required double longitude,
    required String addressLine,
    required String city,
    String country = '',
  }) async {
    currentLatitude = latitude;
    currentLongitude = longitude;
    currentAddressLine = addressLine;
    currentCity = city;
    currentCountry = country;
    notifyListeners();
  }

  //*   Clear location data (when needed)
  void clearLocationData() {
    currentLatitude = null;
    currentLongitude = null;
    currentAddressLine = null;
    currentCity = null;
    currentCountry = null;
    notifyListeners();
  }
}
