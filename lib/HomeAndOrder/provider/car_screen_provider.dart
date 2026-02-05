import 'package:voyzo/HomeAndOrder/model/add_vehicle_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehical_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehicle_brand_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehicle_model_response.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dio/dio.dart';

class CarScreenProvider extends ChangeNotifier {
  //*   GET All vehicle
  bool vehicalLoading = false;
  List<VehicalResponseData> vehicles = [];

  Future<BaseModel<VehicleResponse>> showVehicles() async {
    VehicleResponse response;
    try {
      response = await RestClient(DioClient().create()).getVehicles();
      if (response.success == true) {
        vehicles.clear();
        if (response.data != null) {
          vehicles.addAll(response.data!);
        }
      }
      vehicalLoading = false;
      notifyListeners();
    } catch (error) {
      vehicalLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET All vehicle
  bool vehicalBrandsLoading = false;
  List<VehicalBrandName> vehicalBrands = [];
  VehicalBrandName? selectedVehicalBrand;

  Future<BaseModel<VehicalBrandResponse>> showVehicalBrands() async {
    VehicalBrandResponse response;
    try {
      selectedVehicalBrand = null;
      response = await RestClient(DioClient().create()).getVehicleBrands();
      if (response.success == true) {
        if (response.data != null) {
          vehicalBrands.clear();
          vehicalBrands.addAll(response.data!);
        }
        vehicalBrandsLoading = false;
        notifyListeners();
      }
    } catch (error) {
      vehicalBrandsLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   GET All vehicle
  bool vehicalModelLoading = false;
  List<VehicleModelsResponseData> vehicalModels = [];
  VehicleModelsResponseData? selectedVehicalModel;

  Future<BaseModel<VehicleModelsResponse>> showVehicalModels(int id) async {
    VehicleModelsResponse response;
    try {
      selectedVehicalModel = null;
      response = await RestClient(DioClient().create()).getVehicleModel(id);
      if (response.success == true) {
        if (response.data != null) {
          vehicalModels.clear();
          vehicalModels.addAll(response.data!);
        }
        vehicalModelLoading = false;
        notifyListeners();
      }
    } catch (error) {
      vehicalModelLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   ADD VEHICAL
  bool addCarLoader = false;

  Future<BaseModel<VehicalAddResponse>> addCar(
      BuildContext context, Map<String, dynamic> body) async {
    VehicalAddResponse response;
    try {
      addCarLoader = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).addVehicle(body);
      if (response.success == true) {
        Fluttertoast.showToast(msg: "Car Added Successfully");
        vehicles.add(response.data!);
        selectedVehicalModel = null;
        selectedVehicalBrand = null;
        if (context.mounted) Navigator.pop(context);
      }
      addCarLoader = false;
      notifyListeners();
    } catch (error) {
      addCarLoader = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //*   DELETE VEHICLE
  bool deleteCarLoader = false;

  Future<void> deleteVehicle(int vehicleId) async {
    try {
      deleteCarLoader = true;
      notifyListeners();
      final response = await RestClient(DioClient().create()).deleteVehicle(vehicleId);
      // SimpleResponse has fields: status (String?), code (int?), message (String?)
      // Treat code == 200 or status == 'success' as successful deletion
      final bool ok = (response.code == 200) || (response.status?.toLowerCase() == 'success');
      if (ok) {
        final msg = (response.message?.isNotEmpty ?? false) ? response.message! : "Car Deleted Successfully";
        Fluttertoast.showToast(msg: msg);
        // Refresh list from backend to keep provider state authoritative
        await showVehicles();
      } else {
        final msg = (response.message?.isNotEmpty ?? false) ? response.message! : "Failed to delete car";
        Fluttertoast.showToast(msg: msg);
      }
      deleteCarLoader = false;
      notifyListeners();
    } catch (error) {
      deleteCarLoader = false;
      notifyListeners();
      Fluttertoast.showToast(msg: "Failed to delete car");
    }
  }
}
