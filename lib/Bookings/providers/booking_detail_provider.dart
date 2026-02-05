import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:voyzo/Profile/models/booking_details_response.dart';

import '../../Network/api_service.dart';

class BookingDetailProvider extends ChangeNotifier {
  bool bookingDetailsLoading = false;
  BookingDetailsResponseData? details;

  Future<BaseModel<BookingDetailsResponse>> bookingDetails(int id) async {
    BookingDetailsResponse response;

    try {
      bookingDetailsLoading = true;
      notifyListeners();

      final dio = DioClient().create();
      response = await RestClient(dio).getBookingDetails(id);

      if (response.success == true && response.data != null) {
        details = response.data!;
        
        if (kDebugMode) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            print("🟦 DETAIL STATUS:");
            print("• status (int): ${details?.status}");
            print("• paymentStatus: ${details?.paymentStatus}");
            print("• createdAt: ${details?.createdAt}");
            print("• updatedAt: ${details?.updatedAt}");
            print("• startTime: ${details?.startTime}");
            print("• endTime: ${details?.endTime}");
            print("• review != null: ${details?.review != null}");
          });
        }
      }

      bookingDetailsLoading = false;
      notifyListeners();
    } catch (error) {
      bookingDetailsLoading = false;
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

    return BaseModel()..data = response;
  }
}
