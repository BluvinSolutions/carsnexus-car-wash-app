import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:voyzo/Profile/models/booking_payment_response.dart';
import 'package:voyzo/Profile/models/payment_keys_response.dart';

import '../../Network/api_service.dart';

class BookingPaymentProvider extends ChangeNotifier {
  /// Loading state for payment operations
  bool paymentLoading = false;

  /// Payment gateway keys and configuration
  String stripePublish = "";
  String stripeSecret = "";
  String razorpayKey = "";
  String paypalClientId = "";
  String paypalSecret = "";

  /// Currency and amount tracking
  String currency = "USD";
  String currencyCode = "\$";
  int? bookingId;
  double? paymentAmount;

  /// Gateway availability flags
  bool isPaypal = false;
  bool isStripe = false;
  bool isRazorpay = false;

  /// Payment processing state
  bool paymentProcess = false;

  /// Fetch payment gateway keys from backend
  Future<BaseModel<PaymentKeysResponse>> getPaymentKeys() async {
    PaymentKeysResponse response;
    try {
      paymentLoading = true;
      notifyListeners();

      final dio = DioClient().create();
      response = await RestClient(dio).getPaymentSettings();

      if (response.success == true && response.data != null) {
        // Update gateway configuration from backend response
        stripePublish = response.data!.stripeKey ?? "";
        stripeSecret = response.data!.stripeSecret ?? "";
        razorpayKey = response.data!.razorId ?? "";
        paypalClientId = response.data!.pSandboxClientId ?? "";
        paypalSecret = response.data!.pProductionClientId ?? "";
        currency = response.data!.currency ?? "USD";
        currencyCode = response.data!.currencySymbol ?? "\$";

        // Set gateway availability based on backend flags
        isPaypal = response.data!.paypalStatus == 1;
        isStripe = response.data!.stipeStatus == 1;
        isRazorpay = response.data!.razorStatus == 1;

        if (kDebugMode) {
          print('✅ Payment keys loaded: Stripe=$isStripe, Razorpay=$isRazorpay, PayPal=$isPaypal');
        }
      }

      paymentLoading = false;
      notifyListeners();
      return BaseModel()..data = response;
    } catch (error) {
      paymentLoading = false;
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

  /// Process Stripe payment (mock implementation for now)
  ///
  /// TODO: Integrate real Stripe SDK when ready
  /// - Initialize Stripe payment sheet with real stripe_secret
  /// - Present payment UI to user
  /// - Capture real transaction ID from Stripe response
  /// - Call paymentAPI() to confirm payment in backend
  Future<String?> stripePayment(int id, double amount, String currencyCode) async {
    try {
      bookingId = id;
      paymentAmount = amount;

      // TODO: Uncomment when Stripe SDK integration is ready
      // final paymentIntent = await _createStripePaymentIntent(
      //   amount.toString(),
      //   currencyCode,
      // );
      // await Stripe.instance.initPaymentSheet(
      //   paymentSheetParameters: SetupPaymentSheetParameters(
      //     paymentIntentClientSecret: paymentIntent['client_secret'],
      //     merchantDisplayName: 'Voyzo',
      //   ),
      // );
      // await Stripe.instance.presentPaymentSheet();

      // Mock: Simulate payment processing delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock: Return transaction ID
      final mockTransactionId = "stripe_mock_${DateTime.now().millisecondsSinceEpoch}";

      if (kDebugMode) {
        print('🔴 [MOCK] Stripe Payment: ID=$id, Amount=$amount, TxID=$mockTransactionId');
      }

      return mockTransactionId;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Stripe Payment Error: $e');
      }
      return null; // Returning null indicates payment failure
    }
  }

  /// Process Razorpay payment (mock implementation for now)
  ///
  /// TODO: Integrate real Razorpay SDK when ready
  /// - Initialize Razorpay instance
  /// - Set up event listeners (success, error, external wallet)
  /// - Open Razorpay payment UI
  /// - Capture real transaction ID from success event
  /// - Call paymentAPI() to confirm payment in backend
  Future<String?> razorpayPayment(int id, double amount, String currency) async {
    try {
      bookingId = id;
      paymentAmount = amount;

      // TODO: Uncomment when Razorpay SDK integration is ready
      // final razorpay = Razorpay();
      // razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
      // razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
      // razorpay.open({
      //   'key': razorpayKey,
      //   'amount': (amount * 100).toInt(),
      //   'currency': currency,
      //   'name': 'Voyzo',
      //   'retry': {'enabled': true, 'max_count': 1},
      // });

      // Mock: Simulate payment processing delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock: Return transaction ID
      final mockTransactionId = "razorpay_mock_${DateTime.now().millisecondsSinceEpoch}";

      if (kDebugMode) {
        print('🔴 [MOCK] Razorpay Payment: ID=$id, Amount=$amount, TxID=$mockTransactionId');
      }

      return mockTransactionId;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Razorpay Payment Error: $e');
      }
      return null; // Returning null indicates payment failure
    }
  }

  /// Confirm payment in backend after successful payment gateway transaction
  Future<BaseModel<BookingPaymentResponse>> paymentAPI(
    int id,
    Map<String, dynamic> body,
  ) async {
    BookingPaymentResponse response;
    try {
      paymentProcess = true;
      notifyListeners();

      final dio = DioClient().create();
      response = await RestClient(dio).bookingPayment(id, body);

      if (response.success == true) {
        Fluttertoast.showToast(msg: response.msg ?? 'Payment confirmed');
        if (kDebugMode) {
          print('✅ Payment API Success: ${response.msg}');
        }
      }

      paymentProcess = false;
      notifyListeners();
      return BaseModel()..data = response;
    } catch (error) {
      paymentProcess = false;
      notifyListeners();

      if (kDebugMode) {
        print('❌ Payment API Error: $error');
      }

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

  /// Process cash payment (stub for future implementation)
  void cashPayment() {
    // TODO: Implement cash payment handling
    // This could involve:
    // - Marking booking as "awaiting payment"
    // - Notifying service provider
    // - Setting payment reminder
    if (kDebugMode) {
      print('💵 [STUB] Cash Payment Handler - To be implemented');
    }
  }
}

