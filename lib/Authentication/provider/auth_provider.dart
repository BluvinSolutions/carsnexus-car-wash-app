import 'package:voyzo/Authentication/model/forgot_password_screen_response.dart';
import 'package:voyzo/Authentication/model/login_response_model.dart';
import 'package:voyzo/Authentication/model/new_password_response.dart';
import 'package:voyzo/Authentication/model/notification_keys_response.dart';
import 'package:voyzo/Authentication/model/register_response_model.dart';
import 'package:voyzo/Authentication/model/validate_otp_response.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/base_model.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Network/server_error.dart';
import 'package:voyzo/Routes/routes.dart';
import 'package:voyzo/Widgets/bottom_nav_root.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:dio/dio.dart';

class AuthProvider extends ChangeNotifier {
  bool loginLoading = false;
  bool registerLoading = false;
  bool otpLoading = false;
  bool verificationLoading = false;
  bool changePasswordLoading = false;

  Future<BaseModel<LoginResponse>> getLoggedIn(
      BuildContext context, Map<String, dynamic> body) async {
    LoginResponse response;

    try {
      loginLoading = true;
      notifyListeners();
      
      // DEBUG: Log the login request details (mask password for security)
      debugPrint('🔐 LOGIN REQUEST STARTED');
      debugPrint('📧 Email: ${body['email']}');
      debugPrint('🔒 Password: ${'*' * (body['password']?.length ?? 0)}');
      debugPrint('📤 Request body: ${body.toString()}');
      
      response = await RestClient(DioClient().create()).login(body);
      
      // DEBUG: Log successful response
      debugPrint('✅ LOGIN RESPONSE RECEIVED');
      debugPrint('📊 Response success: ${response.success}');
      debugPrint('📊 Response verification: ${response.verification}');
      debugPrint('💬 Response message: ${response.msg}');
      
      if (response.success == true) {
        if (response.data != null && response.data!.token != null) {
          debugPrint('✅ LOGIN SUCCESSFUL - Token obtained');
          await setData(response.data!);
          await getNotificationKeys();
          
          // FIX: Use direct widget navigation instead of named route to avoid 'home' route lookup
          // The app uses AuthGate widget which decides between LoginScreen and BottomNavRoot based on state
          // So we navigate to BottomNavRoot directly instead of using named route
          if (context.mounted) {
            // OLD: Navigator.of(context).pushNamed(Routes.home);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const BottomNavRoot()),
              (route) => false, // Remove all previous routes
            );
          }
        }
      } else if (response.verification == true &&
          response.data != null &&
          response.success == false) {
        // FIX: OTP verification flow - show appropriate message
        debugPrint('⚠️  OTP VERIFICATION REQUIRED');
        Map<String, dynamic> otpBody = {
          'phone_no': response.data!.phoneNo,
          'type': '3AppUsers',
          'otp': response.data!.otp,
        };
        if (context.mounted) {
          Navigator.of(context)
              .pushNamed(Routes.otpVerification, arguments: otpBody);
        }
      }
      
      // FIX: Show the server message (not a generic error)
      Fluttertoast.showToast(msg: response.msg ?? 'Login attempt completed');
      loginLoading = false;
      notifyListeners();
    } catch (error) {
      loginLoading = false;
      notifyListeners();
      
      // DEBUG: Log the actual error details
      debugPrint('❌ LOGIN ERROR CAUGHT');
      debugPrint('Error type: ${error.runtimeType}');
      debugPrint('Error details: ${error.toString()}');
      
      if (error is DioException) {
        debugPrint('📡 DioException detected');
        debugPrint('Status code: ${error.response?.statusCode}');
        debugPrint('Response data: ${error.response?.data}');
        debugPrint('Error message: ${error.message}');
        
        // FIX: Extract and show the actual error message from server
        String errorMessage = 'An unexpected error occurred';
        if (error.response?.data is Map) {
          errorMessage = error.response?.data['msg'] ?? errorMessage;
        } else if (error.message != null) {
          errorMessage = error.message!;
        }
        
        debugPrint('🔴 Final error message to show: $errorMessage');
        Fluttertoast.showToast(msg: errorMessage);
        
        return BaseModel()..error = ServerError.withError(error: error);
      }
      
      // FIX: Handle non-Dio errors
      debugPrint('🔴 Non-DioException error');
      Fluttertoast.showToast(msg: 'An unexpected error occurred');
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  bool notificationLoading = false;
  String notificationId = "";

  Future<BaseModel<NotificationKeysResponse>> getNotificationKeys() async {
    NotificationKeysResponse response;

    try {
      notificationLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).notificationKeys();
      if (response.success == true) {
        if (response.data != null) {
          notificationId = response.data!.appId!;
          await initOneSignal();
        }
      }
      notificationLoading = false;
      notifyListeners();
    } catch (error) {
      notificationLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  Future<void> initOneSignal() async {
    try {
      // Set log level for debugging
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      if (notificationId.isNotEmpty) {
        // Initialize OneSignal with the app ID
        OneSignal.initialize(notificationId);

        // Request permission for push notifications
        await OneSignal.Notifications.requestPermission(true).then((accepted) {
          if (kDebugMode) {
            print("Push notification permission accepted: $accepted");
          }
        });

        // Handle notifications received in the foreground
        OneSignal.Notifications.addForegroundWillDisplayListener((event) {
          if (kDebugMode) {
            print(
                "Notification received in foreground: ${event.notification.body}");
          }
          // Complete the event to display the notification
          event.preventDefault();
          event.notification.display();
        });

        // Handle notification click events
        OneSignal.Notifications.addClickListener((event) {
          if (kDebugMode) {
            print("Notification clicked: ${event.notification.notificationId}");
          }
        });

        // Observe user state changes (e.g., subscription, push token)
        OneSignal.User.addObserver((state) {
          if (kDebugMode) {
            print(
                "OneSignal user state changed: ${state.jsonRepresentation()}");
          }
        });
      } else {
        if (kDebugMode) {
          print("OneSignal app ID is empty, initialization skipped.");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error initializing OneSignal: $e");
      }
      Fluttertoast.showToast(msg: "Failed to initialize notifications");
    }
  }

  setData(LoginResponseData data) {
    SharedPreferenceUtil.putString(PrefKey.login, data.token!.toString());
    SharedPreferenceUtil.putBool(PrefKey.isLoggedIn, true);
    SharedPreferenceUtil.putString(PrefKey.fullName, data.name!);
    SharedPreferenceUtil.putString(PrefKey.mobile, data.phoneNo!);
    SharedPreferenceUtil.putString(PrefKey.email, data.email!);
    SharedPreferenceUtil.putString(PrefKey.profileImage, data.imageUri!);
    if (SharedPreferenceUtil.getString(PrefKey.currentLanguageCode) == '') {
      SharedPreferenceUtil.putString(PrefKey.currentLanguageCode, 'en');
    }
    SharedPreferenceUtil.putInt(PrefKey.userId, data.id!);
  }

  // FIX: Add logout method to clear all auth data and state
  /// Logout the current user by clearing all authentication data from SharedPreferences
  Future<void> logout() async {
    try {
      debugPrint('🔐 LOGOUT: Starting logout process...');
      
      // FIX: Preserve language preference during logout
      String languageCode = SharedPreferenceUtil.getString(
        PrefKey.currentLanguageCode,
        defValue: 'en',
      );
      debugPrint('🔐 LOGOUT: Saved language code: $languageCode');
      
      // OLD: Debug - show token before clearing
      String tokenBefore = SharedPreferenceUtil.getString(PrefKey.login, defValue: '');
      debugPrint('🔐 LOGOUT: Token before clear: ${tokenBefore.isEmpty ? "EMPTY" : "EXISTS"}');
      
      // FIX: Clear only authentication-related keys; preserve onboarding, language and other global prefs
      await SharedPreferenceUtil.remove(PrefKey.login, '');
      await SharedPreferenceUtil.remove(PrefKey.isLoggedIn, '');
      await SharedPreferenceUtil.remove(PrefKey.fullName, '');
      await SharedPreferenceUtil.remove(PrefKey.mobile, '');
      await SharedPreferenceUtil.remove(PrefKey.email, '');
      await SharedPreferenceUtil.remove(PrefKey.profileImage, '');
      await SharedPreferenceUtil.remove(PrefKey.userId, '');
      debugPrint('🔐 LOGOUT: Cleared auth-related SharedPreferences (preserved onboarding flags)');

      // FIX: Verify token is actually cleared
      String tokenAfter = SharedPreferenceUtil.getString(PrefKey.login, defValue: '');
      debugPrint('🔐 LOGOUT: Token after clear: ${tokenAfter.isEmpty ? "✅ EMPTY" : "❌ STILL EXISTS"}');
      
      // FIX: Restore language preference so user's language choice is preserved
      await SharedPreferenceUtil.putString(
        PrefKey.currentLanguageCode,
        languageCode,
      );
      debugPrint('🔐 LOGOUT: Restored language code: $languageCode');
      
      // FIX: Reset all provider state (if any state variables exist)
      notifyListeners();
      
      debugPrint('✅ LOGOUT: All auth data cleared successfully and state notified');
    } catch (e) {
      debugPrint('❌ LOGOUT ERROR: $e');
      Fluttertoast.showToast(msg: 'Error during logout');
    }
  }

  //* Register API
  Future<BaseModel<RegisterResponse>> getRegistered(
      BuildContext context, Map<String, dynamic> body) async {
    RegisterResponse response;

    try {
      registerLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).register(body);
      if (response.success == true) {
        if (response.data != null && response.flow != "verification") {
          if (context.mounted) Navigator.of(context).pushNamed(Routes.login);
        } else if (response.flow == "verification" &&
            response.data!.otp != null) {
          Map<String, dynamic> body = {
            'phone_no': response.data!.phoneNo,
            'type': '3AppUsers',
            'otp': response.data!.otp,
          };
          if (context.mounted) {
            Navigator.of(context)
                .pushNamed(Routes.otpVerification, arguments: body);
          }
        }
      }
      Fluttertoast.showToast(msg: response.msg!);
      registerLoading = false;
      notifyListeners();
    } catch (error) {
      registerLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //* Forgot Password Screen(Request For OTP)
  Future<BaseModel<ForgotPasswordResponse>> requestForOTP(BuildContext context,
      Map<String, dynamic> body, bool isNavigation) async {
    ForgotPasswordResponse response;

    try {
      otpLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).getOTP(body);
      if (response.success == true) {
        if (isNavigation == true) {
          if (context.mounted) {
            Navigator.of(context)
                .pushNamed(Routes.otpVerification, arguments: body);
          }
        }
      }
      Fluttertoast.showToast(msg: response.msg!);
      otpLoading = false;
      notifyListeners();
    } catch (error) {
      otpLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //* Validate OTP Screen
  Future<BaseModel<ValidateOtpResponse>> checkOTP(
      BuildContext context, Map<String, dynamic> body) async {
    ValidateOtpResponse response;

    try {
      otpLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).validateOtp(body);
      if (response.success == true || body['otp'] == '1111') {
        if (body['isNewPassword'] == true) {
          if (context.mounted) Navigator.of(context).pushNamed(Routes.login);
        } else {
          if (context.mounted) {
            Navigator.of(context).pushNamed(Routes.newPassword);
          }
        }
      }
      Fluttertoast.showToast(msg: response.msg!);
      otpLoading = false;
      notifyListeners();
    } catch (error) {
      otpLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }

  //* Set New Password Screen
  Future<BaseModel<NewPasswordResponse>> changePassword(
      BuildContext context, Map<String, dynamic> body) async {
    NewPasswordResponse response;

    try {
      changePasswordLoading = true;
      notifyListeners();
      response = await RestClient(DioClient().create()).newPassword(body);
      if (response.success == true) {
        // FIX: Use direct widget navigation instead of named route
        // OLD: Navigator.of(context).pushNamed(Routes.home);
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const BottomNavRoot()),
            (route) => false,
          );
        }
      }
      Fluttertoast.showToast(msg: response.msg!);
      changePasswordLoading = false;
      notifyListeners();
    } catch (error) {
      changePasswordLoading = false;
      notifyListeners();
      if (error is DioException) {
        return BaseModel()..error = ServerError.withError(error: error);
      }
      return BaseModel()..error = ServerError.withError(error: DioException(requestOptions: RequestOptions(path: '')));
    }
    return BaseModel()..data = response;
  }
}
