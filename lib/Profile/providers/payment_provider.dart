// import 'dart:convert';
//
// import 'package:voyzo/Constants/keys_values.dart';
// import 'package:voyzo/Constants/preference_utility.dart';
// import 'package:voyzo/HomeAndOrder/home_screen.dart';
// import 'package:voyzo/Network/api_service.dart';
// import 'package:voyzo/Network/base_model.dart';
// import 'package:voyzo/Network/dio_client.dart';
// import 'package:voyzo/Network/server_error.dart';
// import 'package:voyzo/Profile/models/booking_payment_response.dart';
// import 'package:voyzo/Profile/models/payment_keys_response.dart';
// import 'package:voyzo/Theme/colors.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// // ignore: depend_on_referenced_packages
// import 'package:http/http.dart' as http;
// import 'package:razorpay_flutter/razorpay_flutter.dart';
//
// class PaymentProvider extends ChangeNotifier {
//   bool paymentLoading = false;
//
//   String clientKey = "";
//   String paypalSecret = "";
//   String stripeSecret = "";
//   String stripePublish = "";
//   String razorpayKey = "";
//   String currency = "";
//   String currencyCode = "";
//   int? bookingId;
//   double? paymentAmount;
//   bool isPaypal = false;
//   bool isStripe = false;
//   bool isRazorpay = false;
//
//   Future<BaseModel<PaymentKeysResponse>> getPaymentKeys() async {
//     PaymentKeysResponse response;
//     try {
//       response = await RestClient(RetroApi().dioData()).getPaymentSettings();
//       if (response.success == true) {
//         clientKey = response.data!.pSandboxClientId!;
//         paypalSecret = response.data!.pProductionClientId!;
//         stripePublish = response.data!.stripeKey!;
//         stripeSecret = response.data!.stripeSecret!;
//         razorpayKey = response.data!.razorId!;
//         currency = response.data!.currency!;
//         currencyCode = response.data!.currencySymbol!;
//         response.data!.paypalStatus! == 1 ? isPaypal = true : isPaypal = false;
//         response.data!.stipeStatus! == 1 ? isStripe = true : isStripe = false;
//         response.data!.razorStatus! == 1
//             ? isRazorpay = true
//             : isRazorpay = false;
//
//         if (kDebugMode) {
//           print('DONE');
//         }
//       }
//       paymentLoading = false;
//       notifyListeners();
//     } catch (error) {
//       paymentLoading = false;
//       notifyListeners();
//       return BaseModel()..error = ServerError.withError(error: error);
//     }
//     return BaseModel()..data = response;
//   }
//
//   //*   CASH PAYMENT
//   void cashPayment() {}
//
//   //*   STRIPE PAYMENT
//   Map<String, dynamic> paymentIntent = {};
//
//   void stripePayment(
//       int id, String amount, String currencyCode, BuildContext context) async {
//     try {
//       bookingId = id;
//       paymentAmount = double.parse(amount);
//       paymentIntent = await createPaymentIntent(amount, currencyCode);
//
//       // ignore: use_build_context_synchronously
//       // ignore: use_build_context_synchronously
//
//       //STEP 2: Initialize Payment Sheet
//       await Stripe.instance
//           .initPaymentSheet(
//             paymentSheetParameters: SetupPaymentSheetParameters(
//               paymentIntentClientSecret: paymentIntent['client_secret'],
//               //Gotten from payment intent
//               style: ThemeMode.dark,
//               merchantDisplayName: 'Voyzo',
//             ),
//           )
//           .then((value) {});
//
//       //STEP 3: Display Payment sheet
//       // ignore: use_build_context_synchronously
//       displayPaymentSheet(paymentIntent['id'], context);
//     } catch (err) {
//       throw Exception(err);
//     }
//   }
//
//   displayPaymentSheet(String token, BuildContext context) async {
//     try {
//       await Stripe.instance.presentPaymentSheet().then((value) {
//         showPaymentSheet(token, context);
//         paymentIntent = {};
//       }).onError((error, stackTrace) {
//         throw Exception(error);
//       });
//     } on StripeException catch (e) {
//       if (kDebugMode) {
//         print('Error is:---> $e');
//       }
//       const AlertDialog(
//         surfaceTintColor: AppColors.white,
//         backgroundColor: AppColors.white,
//         shadowColor: AppColors.white,
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               children: [
//                 Icon(
//                   Icons.cancel,
//                   color: Colors.red,
//                 ),
//                 Text("Payment Failed"),
//               ],
//             ),
//           ],
//         ),
//       );
//     } catch (e) {
//       if (kDebugMode) {
//         print('$e');
//       }
//       const AlertDialog(
//         surfaceTintColor: AppColors.white,
//         backgroundColor: AppColors.white,
//         shadowColor: AppColors.white,
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               children: [
//                 Icon(
//                   Icons.cancel,
//                   color: Colors.red,
//                 ),
//                 Text("Payment Failed"),
//               ],
//             ),
//           ],
//         ),
//       );
//     }
//   }
//
//   createPaymentIntent(String amount, String currency) async {
//     try {
//       //Request body
//       Map<String, dynamic> body = {
//         'amount': calculateAmount(amount),
//         'currency': currency,
//       };
//
//       //Make post request to Stripe
//       var response = await http.post(
//         Uri.parse('https://api.stripe.com/v1/payment_intents'),
//         headers: {
//           'Authorization': 'Bearer $stripeSecret',
//           'Content-Type': 'application/x-www-form-urlencoded'
//         },
//         body: body,
//       );
//       return json.decode(response.body);
//     } catch (err) {
//       throw Exception(err.toString());
//     }
//   }
//
//   calculateAmount(String amount) {
//     final calculatedAmount = double.parse(amount) * 100;
//     return calculatedAmount.round().toString();
//   }
//
//   showPaymentSheet(String? paymentId, BuildContext context) {
//     paymentDone(bookingId!, 1, "Stripe", paymentAmount!, paymentId!);
//     showSucessDialog(context, paymentId);
//   }
//
//   //*   RAZORPAY PAYMENT
//   void razorpayPayment(int id, double amount, String? currency) {
//     var options = {
//       'key': razorpayKey,
//       'amount': amount * 100,
//       'name': SharedPreferenceUtil.getString(PrefKey.fullName),
//       'description': 'Package',
//       //widget.pay.currencyCode
//       'currency': currency!,
//       'retry': {'enabled': true, 'max_count': 1},
//       'send_sms_hash': true,
//       'prefill': {
//         'contact':
//             "${SharedPreferenceUtil.getString(PrefKey.country)}${SharedPreferenceUtil.getString(PrefKey.mobile)}",
//         'email': SharedPreferenceUtil.getString(PrefKey.email)
//       },
//     };
//     bookingId = id;
//     paymentAmount = amount;
//     Razorpay razorpay = Razorpay();
//     razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWalletSelected);
//     razorpay.open(options);
//     razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentErrorResponse);
//     razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccessResponse);
//   }
//
//   void handlePaymentErrorResponse(PaymentFailureResponse response) {
//     if (kDebugMode) {
//       print(
//           "Payment Failed ,\nCode: ${response.code}\nDescription: ${response.message}\nMetadata:${response.error.toString()}");
//     }
//   }
//
//   void handleExternalWalletSelected(ExternalWalletResponse response) {
//     debugPrint("External Wallet Selected, ${response.walletName}");
//   }
//
//   void handlePaymentSuccessResponse(
//       int id, PaymentSuccessResponse response, BuildContext context) {
//     showSucessDialog(context, response.paymentId!);
//     paymentDone(bookingId!, 1, "Razorpay", paymentAmount!.toDouble(),
//         response.paymentId!);
//   }
//
//   showSucessDialog(BuildContext context, String paymentToken) {
//     return showDialog(
//       context: context,
//       builder: (context) => SizedBox(
//         height: 100,
//         child: AlertDialog(
//           surfaceTintColor: AppColors.white,
//           backgroundColor: AppColors.white,
//           shadowColor: AppColors.white,
//           title: Text(
//             "Payment Successful!",
//             textAlign: TextAlign.center,
//             style: Theme.of(context)
//                 .textTheme
//                 .titleLarge!
//                 .copyWith(color: AppColors.primary),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               paymentToken.isEmpty
//                   ? const SizedBox.shrink()
//                   : Column(
//                       children: [
//                         Text(
//                           "Transaction ID : ",
//                           maxLines: 2,
//                           textAlign: TextAlign.center,
//                           style: Theme.of(context)
//                               .textTheme
//                               .headlineSmall!
//                               .copyWith(
//                                 color: AppColors.bodyText,
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 14,
//                               ),
//                         ),
//                         Text(
//                           paymentToken,
//                           maxLines: 2,
//                           textAlign: TextAlign.center,
//                           style: Theme.of(context)
//                               .textTheme
//                               .headlineSmall!
//                               .copyWith(
//                                 color: AppColors.bodyText,
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 14,
//                               ),
//                         ),
//                       ],
//                     ),
//               Text(
//                 "Amount : $currencyCode$paymentAmount",
//                 maxLines: 2,
//                 textAlign: TextAlign.center,
//                 style: Theme.of(context).textTheme.headlineSmall!.copyWith(
//                       color: AppColors.bodyText,
//                       fontWeight: FontWeight.w500,
//                       fontSize: 14,
//                     ),
//               ),
//             ],
//           ),
//           actionsPadding: const EdgeInsets.all(8.0),
//           actions: [
//             Container(
//               color: AppColors.primary50,
//               child: TextButton(
//                 onPressed: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (context) => const HomeScreen(),
//                     ),
//                   );
//                 },
//                 child: Text(
//                   "Go to Home",
//                   maxLines: 2,
//                   textAlign: TextAlign.center,
//                   style: Theme.of(context).textTheme.headlineSmall!.copyWith(
//                         color: AppColors.bodyText,
//                         fontWeight: FontWeight.w500,
//                         fontSize: 14,
//                       ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void paymentDone(
//       int id, int status, String method, double amount, String? token) {
//     Map<String, dynamic> body;
//     if (token != null) {
//       body = {
//         'payment_status': status,
//         'payment_method': method,
//         'amount': amount,
//         'payment_token': token,
//       };
//     }
//     body = {
//       'payment_status': status,
//       'payment_method': method,
//       'amount': amount,
//     };
//
//     paymentAPI(id, body);
//   }
//
//   bool paymentProcess = false;
//
//   Future<BaseModel<BookingPaymentResponse>> paymentAPI(
//       int id, Map<String, dynamic> body) async {
//     BookingPaymentResponse response;
//     try {
//       paymentProcess = true;
//       notifyListeners();
//       response =
//           await RestClient(RetroApi().dioData()).bookingPayment(id, body);
//       if (response.success == true) {
//         Fluttertoast.showToast(msg: response.msg!);
//       }
//       paymentProcess = false;
//       notifyListeners();
//     } catch (error) {
//       paymentProcess = false;
//       notifyListeners();
//       return BaseModel()..error = ServerError.withError(error: error);
//     }
//     return BaseModel()..data = response;
//   }
// }

import 'package:dio/dio.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:voyzo/Profile/models/booking_payment_response.dart';
import 'package:voyzo/Profile/models/payment_keys_response.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PaymentProvider extends ChangeNotifier {
  // REAL PAYMENT INTEGRATION WILL BE ADDED LATER
  // UI-ONLY IMPLEMENTATION FOR NOW

  bool paymentLoading = false;

  // Mock payment gateway keys (hardcoded for UI testing)
  String clientKey = "mock_paypal_client_id";
  String paypalSecret = "mock_paypal_secret";
  String stripeSecret = "mock_stripe_secret";
  String stripePublish = "mock_stripe_publishable";
  String razorpayKey = "mock_razorpay_key";
  String currency = "USD";
  String currencyCode = "\$";
  int? bookingId;
  double? paymentAmount;
  bool isPaypal = true;  // Mock: All enabled for UI preview
  bool isStripe = true;
  bool isRazorpay = true;

  /// Mock payment keys - returns mock data without hitting backend
  Future<BaseModel<PaymentKeysResponse>> getPaymentKeys() async {
    // TODO: Integrate with real payment gateway API later
    // For now, simulate a short delay and return mock data
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      paymentLoading = false;
      notifyListeners();
      return BaseModel()..data = null;
    } catch (error) {
      paymentLoading = false;
      notifyListeners();
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
  }

  /// Mock Stripe payment - UI only
  Future<bool> stripePayment(int id, String amount, String currencyCode, BuildContext context) async {
    // TODO: Integrate Stripe payment SDK later
    // For now, simulate payment UI
    try {
      bookingId = id;
      paymentAmount = double.parse(amount);
      
      // TODO: Initialize real Stripe payment sheet
      // await Stripe.instance.initPaymentSheet(...);
      // await Stripe.instance.presentPaymentSheet();
      
      // Simulate payment delay
      await Future.delayed(const Duration(seconds: 2));
      
      // Mock: Show success
      // TODO: Call real backend endpoint: paymentAPI() when ready
      _showMockSuccessDialog(context, "STRIPE-MOCK-${DateTime.now().millisecondsSinceEpoch}");
      return true;
    } catch (e) {
      _showMockErrorDialog(context);
      return false;
    }
  }

  /// Mock error dialog
  void _showMockErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        surfaceTintColor: AppColors.white,
        backgroundColor: AppColors.white,
        content: Row(children: [Icon(Icons.cancel, color: Colors.red), SizedBox(width: 8), Text("Payment Failed (Mock)")]),
      ),
    );
  }

  /// Mock success dialog
  void _showMockSuccessDialog(BuildContext context, String transactionId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        surfaceTintColor: AppColors.white,
        backgroundColor: AppColors.white,
        title: const Text("Payment Successful (Mock)!", textAlign: TextAlign.center, style: TextStyle(color: AppColors.primary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Transaction ID:", style: TextStyle(fontSize: 14)),
            Text(transactionId, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Text("Amount: $currencyCode$paymentAmount", style: const TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_), child: const Text("OK")),
        ],
      ),
    );
  }

  /// Mock Razorpay payment - UI only
  Future<bool> razorpayPayment(int id, double amount, String currency) async {
    // TODO: Integrate Razorpay payment SDK later
    bookingId = id;
    paymentAmount = amount;
    
    // TODO: Initialize real Razorpay and open payment UI
    // _razorpay = Razorpay();
    // _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    // _razorpay.open(options);
    
    // Mock: Simulate payment submission
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock success (in real flow, callbacks would handle this)
    if (navigatorKey.currentContext != null) {
      _showMockSuccessDialog(navigatorKey.currentContext!, "RAZORPAY-MOCK-${DateTime.now().millisecondsSinceEpoch}");
      await Future.delayed(const Duration(seconds: 2));
      Navigator.of(navigatorKey.currentContext!).pop(true);
    }
    
    return true;
  }

  /// Mock payment done - does NOT call backend API
  Future<void> paymentDone(int id, int status, String method, double amount, String? token) async {
    // TODO: Implement real backend endpoint: POST /booking/{id}/payment
    // when payment gateway integration is complete
    
    // For now: just print to console and update state
    if (kDebugMode) {
      print('MOCK Payment Done: ID=$id, Method=$method, Amount=$amount, Token=$token');
    }
    
    notifyListeners();
  }

  bool paymentProcess = false;

  /// Mock payment API - does NOT call real backend
  Future<BaseModel<BookingPaymentResponse>> paymentAPI(int id, Map<String, dynamic> body) async {
    // TODO: Integrate with real bookingPayment endpoint later
    try {
      paymentProcess = true;
      notifyListeners();
      
      // TODO: Uncomment when ready to connect to backend
      // final dio = DioClient().create();
      // final response = await RestClient(dio).bookingPayment(id, body);
      
      // For now: mock success
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (kDebugMode) {
        print('MOCK bookingPayment API called: $body');
      }
      
      paymentProcess = false;
      notifyListeners();
      return BaseModel()..data = null;
    } catch (error) {
      paymentProcess = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      } else {
        return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
      }
    }
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
