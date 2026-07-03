import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'dio_client_factory.dart';
import '../helper/api_error.dart';
import '../helper/shared_preferences.dart';

class VerifyIapResult {
  final String status;
  final String? message;

  const VerifyIapResult({required this.status, this.message});

  factory VerifyIapResult.fromJson(Map<String, dynamic> json) {
    return VerifyIapResult(
      status: (json['status'] as String?) ?? '',
      message: json['message'] as String?,
    );
  }

  bool get isCompleted {
    final normalized = status.toLowerCase();
    return normalized == 'completed' ||
        normalized == 'success' ||
        normalized == 'verified';
  }
}

class IapApiService {
  IapApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  Future<Options?> _authOptions() async {
    final token = await SharedPreference.getToken();
    if (token != null && token.isNotEmpty) {
      return Options(headers: {'Authorization': 'Bearer $token'});
    }
    return null;
  }

  /// POST /payments/(apple|google)/verify — verify store receipt and unlock the exam.
  Future<VerifyIapResult> verifyPurchase({
    required String examId,
    required PurchaseDetails purchase,
  }) async {
    final id = examId.trim();
    if (id.isEmpty) {
      throw ApiException(
        const ApiErrorModel(
          message: 'Exam ID is required',
          statusCode: null,
          errorType: ApiErrorType.badRequest,
        ),
      );
    }

    // Determine endpoint based on platform
    final String platformPath = Platform.isIOS ? 'apple' : 'google';
    final String url = '/payments/$platformPath/verify';

    final transactionId = (purchase.purchaseID ?? '').trim();
    final verificationData = purchase.verificationData.serverVerificationData;

    debugPrint('[IapApiService] Verifying $platformPath purchase:');
    debugPrint('  URL: $url');
    debugPrint('  ExamID: $id');
    debugPrint('  ProductID: ${purchase.productID}');
    debugPrint('  TransactionID: $transactionId');

    try {
      final response = await _dio.post(
        url,
        data: {
          'examId': id,
          'productId': purchase.productID,
          'transactionId': transactionId,
          'verificationData': verificationData,
        },
        options: await _authOptions(),
      );

      final json = response.data as Map<String, dynamic>;
      debugPrint('[IapApiService] Response: $json');

      // Merge root fields (status/message) with data fields to ensure VerifyIapResult can find them
      final Map<String, dynamic> resultData = Map.from(json);
      if (json['data'] is Map<String, dynamic>) {
        resultData.addAll(json['data'] as Map<String, dynamic>);
      }

      return VerifyIapResult.fromJson(resultData);
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final errorMessage = responseData is Map ? (responseData['message'] ?? responseData['error'] ?? e.message) : e.message;

      debugPrint('[IapApiService] DioError: $errorMessage');
      debugPrint('[IapApiService] Status Code: ${e.response?.statusCode}');
      debugPrint('[IapApiService] Response Data: $responseData');

      // Throw with detailed message for UI to catch
      throw ApiException(
        ApiErrorModel(
          message: 'Backend Verification Failed: $errorMessage',
          statusCode: e.response?.statusCode,
          errorType: ApiErrorType.serverError,
        ),
      );
    } catch (e) {
      debugPrint('[IapApiService] Unknown Error: $e');
      if (e is ApiException) rethrow;
      throw ApiErrorMapper.fromUnknown(e);
    }
  }
}
