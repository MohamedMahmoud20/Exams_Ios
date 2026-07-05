import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'dio_client_factory.dart';
import '../helper/api_error.dart';
import '../../tests/models/exam_model.dart';
import '../../tests/models/exam_detail_model.dart';

class ExamsApiService {
  ExamsApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  /// GET /exams — returns list of exams with pagination.
  Future<ExamsResponse> getExams({String? token}) async {
    try {
      final response = await _dio.get(
        '/exams',
        options:
            token != null
                ? Options(headers: {'Authorization': 'Bearer $token'})
                : null,
      );
      final json = response.data as Map<String, dynamic>;
      return ExamsResponse.fromJson(json);
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  Future<AppleIapTiersResponse> getAppleIapTiers({String? token}) async {
    try {
      final response = await _dio.get(
        '/payments/apple/tiers',
        options:
            token != null
                ? Options(headers: {'Authorization': 'Bearer $token'})
                : null,
      );
      final json = response.data as Map<String, dynamic>;
      return AppleIapTiersResponse.fromJson(json);
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  /// GET /exams/:id — returns exam detail with questions.
  Future<ExamDetailResponse> getExamById({
    required String examId,
    String? token,
  }) async {
    try {
      final response = await _dio.get(
        '/exams/$examId',
        options:
            token != null
                ? Options(headers: {'Authorization': 'Bearer $token'})
                : null,
      );
      final json = response.data as Map<String, dynamic>;
      return ExamDetailResponse.fromJson(json);
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  /// POST /exams/:id/solve — submit exam answers. Returns my-result id when API includes it.
  Future<String?> solveExam({
    required String examId,
    required List<int> answers,
    String? token,
  }) async {
    final url = '/exams/$examId/solve';
    final payload = {'answers': answers};
    debugPrint('[API] POST $url');
    debugPrint('[API] Payload: $payload');
    try {
      final response = await _dio.post(
        url,
        data: payload,
        options:
            token != null
                ? Options(headers: {'Authorization': 'Bearer $token'})
                : null,
      );
      return _parseSolveResultId(response.data);
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  static String? _parseSolveResultId(dynamic raw) {
    if (raw == null) return null;
    if (raw is! Map<String, dynamic>) return null;
    final data = raw['data'];
    if (data is Map<String, dynamic>) {
      return data['_id'] as String? ??
          data['id'] as String? ??
          data['resultId'] as String? ??
          data['result_id'] as String?;
    }
    return raw['_id'] as String? ??
        raw['id'] as String? ??
        raw['resultId'] as String? ??
        raw['result_id'] as String?;
  }
}
