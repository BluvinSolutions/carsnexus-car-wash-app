import 'package:dio/dio.dart' hide Headers;
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ServerError implements Exception {
  int? _errorCode;
  String? _errorMessage;

  ServerError.withError({required DioException error}) {
    _handleError(error);
  }

  int? getErrorCode() => _errorCode;

  String? getErrorMessage() => _errorMessage;

  void _handleError(DioException error) {
    String msg = 'An unexpected error occurred.';

    if (kDebugMode) {
      debugPrint('🔴 ServerError._handleError called');
      debugPrint('Error type: ${error.type}');
      debugPrint('Error message: ${error.message}');
      debugPrint('Response available: ${error.response != null}');
    }

    // If response is available, handle response-based errors
    if (error.response != null) {
      _errorCode = error.response!.statusCode;
      
      // DEBUG: Log response details
      if (kDebugMode) {
        debugPrint('📡 Response status: $_errorCode');
        debugPrint('📡 Response data type: ${error.response!.data.runtimeType}');
        debugPrint('📡 Response data: ${error.response!.data}');
      }

      // FIX: Extract server message with better handling
      final serverMsg = _extractServerMessage(error.response!.data);
      msg = serverMsg ?? msg;
      _errorMessage = msg;

      if (kDebugMode) {
        debugPrint('📡 Final error message: $msg');
      }

      if (_errorCode == 401) {
        Fluttertoast.showToast(msg: msg);
        return;
      }

      if (error.type == DioExceptionType.badResponse ||
          error.type == DioExceptionType.unknown ||
          error.type == DioExceptionType.badCertificate) {
        if (kDebugMode) print(msg);
        Fluttertoast.showToast(msg: msg);
        return;
      }
    }

    // Handle cases with no response or specific error types
    if (error.type == DioExceptionType.cancel) {
      msg = 'Request was cancelled.';
    } else if (error.type == DioExceptionType.connectionError) {
      msg = 'Connection failed. Please check internet connection.';
    } else if (error.type == DioExceptionType.connectionTimeout) {
      msg = 'Connection timeout.';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      msg = 'Receive timeout in connection.';
    } else if (error.type == DioExceptionType.sendTimeout) {
      msg = 'Receive timeout in send request.';
    }

    // Persist final message for BaseModel / UI use
    _errorMessage = msg;

    if (kDebugMode) print('🔴 Final ServerError message: $msg');
    Fluttertoast.showToast(msg: msg);
  }

  // FIX: Helper method to safely extract server error message
  String? _extractServerMessage(dynamic data) {
    try {
      if (data is Map) {
        // Try different common message field names
        return data['msg'] ??
            data['message'] ??
            data['error'] ??
            data['error_message'];
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error extracting server message: $e');
      }
      return null;
    }
  }
}
