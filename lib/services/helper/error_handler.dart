import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/screens/login_screen.dart';
import '../../common/no_connection_dialog.dart';
import 'api_error.dart';
import 'shared_preferences.dart';

class ErrorHandler {
  static String handleDioError(dio.DioException error) {
    String errorMessage = "unexpected_error".tr;

    switch (error.type) {
      case dio.DioExceptionType.connectionTimeout:
        errorMessage = "connection_timeout".tr;
        break;
      case dio.DioExceptionType.sendTimeout:
        errorMessage = "send_timeout".tr;
        break;
      case dio.DioExceptionType.receiveTimeout:
        errorMessage = "receive_timeout".tr;
        break;
      case dio.DioExceptionType.badCertificate:
        errorMessage = "bad_certificate".tr;
        break;
      case dio.DioExceptionType.badResponse:
        errorMessage = _handleStatusCode(error.response?.statusCode, error.response?.data);
        break;
      case dio.DioExceptionType.cancel:
        errorMessage = "request_cancelled".tr;
        break;
      case dio.DioExceptionType.connectionError:
        errorMessage = "no_internet_connection".tr;
        break;
      case dio.DioExceptionType.unknown:
        errorMessage = "unknown_error".tr;
        break;
    }

    return errorMessage;
  }

  static String _handleStatusCode(int? statusCode, dynamic responseData) {
    switch (statusCode) {
      case 400:
        return _extractErrorMessage(responseData) ?? "bad_request".tr;
      case 401:
        return _extractErrorMessage(responseData) ?? "unauthorized".tr;
      case 403:
        return _extractErrorMessage(responseData) ?? "forbidden".tr;
      case 404:
        return _extractErrorMessage(responseData) ?? "not_found".tr;
      case 409:
        return _extractErrorMessage(responseData) ?? "conflict".tr;
      case 422:
        return _extractErrorMessage(responseData) ?? "validation_error".tr;
      case 429:
        return _extractErrorMessage(responseData) ?? "too_many_requests".tr;
      case 500:
        return _extractErrorMessage(responseData) ?? "server_error".tr;
      case 502:
        return _extractErrorMessage(responseData) ?? "bad_gateway".tr;
      case 503:
        return _extractErrorMessage(responseData) ?? "service_unavailable".tr;
      case 504:
        return _extractErrorMessage(responseData) ?? "gateway_timeout".tr;
      default:
        return "unexpected_error".tr;
    }
  }

  static String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;

    try {
      if (responseData is Map<String, dynamic>) {
        // API style: { "status": "fail", "errors": ["message1", "message2"] }
        final errors = responseData['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          return first is String ? first : first.toString();
        }
        return responseData['message'] ??
            responseData['error'] ??
            responseData['detail'] ??
            responseData['msg'] ??
            responseData['error_description'];
      } else if (responseData is String) {
        return responseData;
      }
    } catch (e) {
      return null;
    }

    return null;
  }

  static void handleErrorWithToast({ required BuildContext context, required dynamic error, String? customMessage }) {
    String errorMessage;

    if (error is dio.DioException) {
      errorMessage = handleDioError(error);
    } else {
      errorMessage = customMessage ?? "unexpected_error".tr;
    }

    // createToast(context: context, message: errorMessage);
  }

  static String handleError(dynamic error, {String? customMessage}) {
    if (error is ApiException) {
      return error.message;
    } else if (error is dio.DioException) {
      return handleDioError(error);
    } else {
      return customMessage ?? "unexpected_error".tr;
    }
  }

  static bool isNetworkError(dio.DioException error) {
    return error.type == dio.DioExceptionType.connectionError || error.type == dio.DioExceptionType.connectionTimeout
        || error.type == dio.DioExceptionType.receiveTimeout || error.type == dio.DioExceptionType.sendTimeout;
  }

  /// Returns true if [error] is a DioException due to no connection / timeouts.
  static bool isNetworkErrorDynamic(dynamic error) {
    if (error is ApiException) return error.isNetworkError;
    return error is dio.DioException && isNetworkError(error);
  }

  /// Shows a friendly no-internet dialog when [error] is a network error.
  /// Uses [context] if provided, otherwise [navigatorKey.currentContext].
  static void showNetworkErrorAlert(dynamic error, [BuildContext? context]) {
    if (!isNetworkErrorDynamic(error)) return;
    final ctx = context ?? _navigatorKey?.currentContext;
    if (ctx == null || !ctx.mounted) return;
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => const NoConnectionDialog(),
    );
  }

  static GlobalKey<NavigatorState>? _navigatorKey;
  static set navigatorKey(GlobalKey<NavigatorState>? key) => _navigatorKey = key;

  static bool _unauthorizedLogoutInProgress = false;

  /// Clears session and navigates to [LoginScreen] when an authenticated API call returns 401.
  /// Safe to call from Dio interceptors; uses [navigatorKey] (same as root [GetMaterialApp]).
  static Future<void> handleUnauthorizedSession() async {
    if (_unauthorizedLogoutInProgress) return;
    _unauthorizedLogoutInProgress = true;
    try {
      await SharedPreference.logout();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final nav = _navigatorKey?.currentState;
        if (nav != null && nav.mounted) {
          nav.pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            (_) => false,
          );
        }
        _unauthorizedLogoutInProgress = false;
      });
    } catch (_) {
      _unauthorizedLogoutInProgress = false;
      rethrow;
    }
  }

  static bool isServerError(dio.DioException error) {
    return error.response?.statusCode != null && error.response!.statusCode! >= 500 && error.response!.statusCode! < 600;
  }

  static bool isClientError(dio.DioException error) {
    return error.response?.statusCode != null && error.response!.statusCode! >= 400 && error.response!.statusCode! < 500;
  }

  static bool shouldRetry(dio.DioException error) {
    return isNetworkError(error) || isServerError(error);
  }
}
