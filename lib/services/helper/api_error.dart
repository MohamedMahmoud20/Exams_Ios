import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum ApiErrorType {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  unprocessableEntity,
  tooManyRequests,
  serverError,
  timeout,
  noInternet,
  parsing,
  malformedResponse,
  cancelled,
  unknown,
}

class ApiErrorModel {
  final bool success;
  final String message;
  final int? statusCode;
  final ApiErrorType errorType;

  const ApiErrorModel({
    this.success = false,
    required this.message,
    required this.statusCode,
    required this.errorType,
  });
}

class ApiException implements Exception {
  final ApiErrorModel error;

  const ApiException(this.error);

  String get message => error.message;
  int? get statusCode => error.statusCode;
  ApiErrorType get errorType => error.errorType;

  bool get isAuthError => statusCode == 401 || statusCode == 403;
  bool get isNetworkError => errorType == ApiErrorType.noInternet || errorType == ApiErrorType.timeout;

  @override
  String toString() => message;
}

class ApiErrorMapper {
  static ApiException fromDio(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;
    final backendMessage = _extractBackendMessage(responseData);
    final type = _mapDioType(e, statusCode);
    final fallbackMessage = _fallbackMessageFor(type, statusCode);
    final message = (backendMessage == null || backendMessage.trim().isEmpty) ? fallbackMessage : backendMessage;

    _logDebug(
      'Dio error mapped',
      statusCode: statusCode,
      type: type,
      raw: e,
      responseData: responseData,
    );

    return ApiException(
      ApiErrorModel(
        message: message,
        statusCode: statusCode,
        errorType: type,
      ),
    );
  }

  static ApiException fromResponseData(dynamic data, {int? statusCode}) {
    final backendMessage = _extractBackendMessage(data);
    final type = _typeForStatusCode(statusCode);
    final message = (backendMessage == null || backendMessage.trim().isEmpty)
        ? _fallbackMessageFor(type, statusCode)
        : backendMessage;
    return ApiException(
      ApiErrorModel(message: message, statusCode: statusCode, errorType: type),
    );
  }

  static ApiException fromParsing(Object error, {int? statusCode}) {
    _logDebug('Parsing error mapped', statusCode: statusCode, type: ApiErrorType.parsing, raw: error);
    return ApiException(
      ApiErrorModel(
        message: 'parsing_error'.tr,
        statusCode: statusCode,
        errorType: ApiErrorType.parsing,
      ),
    );
  }

  static ApiException fromMalformedResponse({int? statusCode}) {
    return ApiException(
      ApiErrorModel(
        message: 'malformed_response'.tr,
        statusCode: statusCode,
        errorType: ApiErrorType.malformedResponse,
      ),
    );
  }

  static ApiException fromUnknown(Object error) {
    _logDebug('Unknown error mapped', type: ApiErrorType.unknown, raw: error);
    return ApiException(
      ApiErrorModel(
        message: 'unexpected_error'.tr,
        statusCode: null,
        errorType: ApiErrorType.unknown,
      ),
    );
  }

  static ApiErrorType _mapDioType(DioException e, int? statusCode) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiErrorType.timeout;
      case DioExceptionType.badCertificate:
        return ApiErrorType.unknown;
      case DioExceptionType.badResponse:
        return _typeForStatusCode(statusCode);
      case DioExceptionType.cancel:
        return ApiErrorType.cancelled;
      case DioExceptionType.connectionError:
        if (e.error is SocketException) return ApiErrorType.noInternet;
        return ApiErrorType.noInternet;
      case DioExceptionType.unknown:
        if (e.error is SocketException) return ApiErrorType.noInternet;
        return ApiErrorType.unknown;
    }
  }

  static ApiErrorType _typeForStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return ApiErrorType.badRequest;
      case 401:
        return ApiErrorType.unauthorized;
      case 403:
        return ApiErrorType.forbidden;
      case 404:
        return ApiErrorType.notFound;
      case 409:
        return ApiErrorType.conflict;
      case 422:
        return ApiErrorType.unprocessableEntity;
      case 429:
        return ApiErrorType.tooManyRequests;
      case 500:
      case 502:
      case 503:
      case 504:
        return ApiErrorType.serverError;
      default:
        return ApiErrorType.unknown;
    }
  }

  static String _fallbackMessageFor(ApiErrorType type, int? statusCode) {
    switch (type) {
      case ApiErrorType.badRequest:
        return 'bad_request'.tr;
      case ApiErrorType.unauthorized:
        return 'unauthorized'.tr;
      case ApiErrorType.forbidden:
        return 'forbidden'.tr;
      case ApiErrorType.notFound:
        return 'not_found'.tr;
      case ApiErrorType.conflict:
        return 'conflict'.tr;
      case ApiErrorType.unprocessableEntity:
        return 'validation_error'.tr;
      case ApiErrorType.tooManyRequests:
        return 'too_many_requests'.tr;
      case ApiErrorType.serverError:
        return 'server_error'.tr;
      case ApiErrorType.timeout:
        return 'connection_timeout'.tr;
      case ApiErrorType.noInternet:
        return 'no_internet_connection'.tr;
      case ApiErrorType.parsing:
        return 'parsing_error'.tr;
      case ApiErrorType.malformedResponse:
        return 'malformed_response'.tr;
      case ApiErrorType.cancelled:
        return 'request_cancelled'.tr;
      case ApiErrorType.unknown:
        if (statusCode == 502) return 'bad_gateway'.tr;
        if (statusCode == 503) return 'service_unavailable'.tr;
        if (statusCode == 504) return 'gateway_timeout'.tr;
        return 'unexpected_error'.tr;
    }
  }

  static String? _extractBackendMessage(dynamic responseData) {
    if (responseData == null) return null;

    try {
      if (responseData is Map<String, dynamic>) {
        final errors = responseData['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          if (first is String) return first;
          if (first is Map<String, dynamic>) {
            final nested = first['message'] ?? first['msg'] ?? first['detail'];
            if (nested is String && nested.trim().isNotEmpty) return nested;
          }
          return first.toString();
        }
        final msg = responseData['message'] ??
            responseData['error'] ??
            responseData['detail'] ??
            responseData['msg'] ??
            responseData['error_description'];
        if (msg is String && msg.trim().isNotEmpty) return msg;
        if (msg != null) return msg.toString();
      }
      if (responseData is String && responseData.trim().isNotEmpty) {
        return responseData;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static void _logDebug(
    String title, {
    int? statusCode,
    ApiErrorType? type,
    Object? raw,
    dynamic responseData,
  }) {
    debugPrint('[API] $title | status=$statusCode | type=$type | raw=$raw');
    if (responseData != null) {
      debugPrint('[API] response=$responseData');
    }
  }
}