import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../Constants/keys_values.dart';
import '../Constants/preference_utility.dart';

class DioClient {
  Dio create() {
    final dio = Dio();
    
    // FIX: Set headers with Content-Type for JSON
    dio.options.headers["Accept"] = "application/json";
    dio.options.headers["Content-Type"] = "application/json";
    
    // FIX: Only add Authorization header if token exists
    final token = SharedPreferenceUtil.getString(PrefKey.login, defValue: '');
    if (token.isNotEmpty) {
      dio.options.headers["Authorization"] = "Bearer $token";
      if (kDebugMode) {
        debugPrint('🔐 DioClient: Authorization header set with token');
      }
    } else {
      if (kDebugMode) {
        debugPrint('🔐 DioClient: No token found, skipping Authorization header');
      }
    }
    
    dio.options.followRedirects = false;
    dio.options.connectTimeout = const Duration(milliseconds: 75000);
    dio.options.receiveTimeout = const Duration(milliseconds: 75000);
    
    // DEBUG: Add request/response interceptor for logging
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            debugPrint('📤 [REQUEST] ${options.method} ${options.path}');
            debugPrint('📤 Headers: ${options.headers}');
            if (options.data != null) {
              debugPrint('📤 Body: ${options.data}');
            }
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('📥 [RESPONSE] ${response.statusCode} ${response.requestOptions.path}');
            debugPrint('📥 Data: ${response.data}');
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            debugPrint('❌ [ERROR] ${error.message}');
            debugPrint('❌ Status: ${error.response?.statusCode}');
            debugPrint('❌ Data: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
    
    return dio;
  }
}
