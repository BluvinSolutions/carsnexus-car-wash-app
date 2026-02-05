import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:voyzo/Profile/models/review_response.dart';
import 'package:voyzo/Profile/models/booking_details_response.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';

import '../../Network/api_service.dart';

class BookingReviewProvider extends ChangeNotifier {
  bool reviewLoader = false;

  /// Injected booking details (optional)
  BookingDetailsResponseData? details;

  /// Call this to attach booking details so review()
  /// can mutate isReviewed + review object
  void attachDetails(BookingDetailsResponseData data) {
    details = data;
  }

  Future<BaseModel<ReviewResponse>> review(Map<String, dynamic> body) async {
    ReviewResponse response;

    try {
      reviewLoader = true;
      notifyListeners();

      final dio = DioClient().create();
      response = await RestClient(dio).sendReview(body);

      if (response.success == true) {
        Fluttertoast.showToast(msg: 'Thanks For Review !');

        if (details != null) {
          details!.isReviewed = true;

          if (response.data != null) {
            details!.review = Review(
              bookingId: response.data!.bookingId,
              cmt: response.data!.cmt,
              createdAt: response.data!.createdAt,
              updatedAt: response.data!.updatedAt,
              employeeId: response.data!.employeeId,
              id: response.data!.id,
              shopId: response.data!.shopId,
              star: response.data!.star,
              userId: response.data!.userId,
              user: response.data!.user,
            );
          }
        }
      }

      reviewLoader = false;
      notifyListeners();
    } catch (error) {
      reviewLoader = false;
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
