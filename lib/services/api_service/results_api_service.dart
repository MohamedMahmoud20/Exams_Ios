import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'dio_client_factory.dart';
import '../helper/api_error.dart';
import '../helper/error_handler.dart';
import '../../results/models/my_result_list_item.dart';
import '../../results/models/my_result_detail.dart';
import '../../utilities/app_constants.dart' show resolveTestTypeByName, testNameDisc, testNameHolland, testNameHerrmann;

class ResultsApiService {
  ResultsApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  static String _normalizeTestType(String key) {
    return resolveTestTypeByName(key);
  }

  /// GET /my-results — returns list grouped by exam type.
  Future<List<MyResultListItem>> getMyResults({required String token}) async {
    try {
      final response = await _dio.get(
        '/my-results',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>? ?? {};
      final list = <MyResultListItem>[];
      for (final entry in data.entries) {
        final typeKey = entry.key;
        final testType = _normalizeTestType(typeKey);
        final items = entry.value as List<dynamic>? ?? [];
        for (final item in items) {
          final map = item as Map<String, dynamic>;
          final id = map['id'] as String? ?? '';
          final dateMadeOn = map['date_made_on'] as String? ?? '';
          final date = _formatDate(dateMadeOn);
          final result = map['result'] as Map<String, dynamic>? ?? {};
          final title = result['title'] as Map<String, dynamic>? ?? {};
          final code = result['code'] as String? ?? '';
          list.add(MyResultListItem(
            id: id,
            testType: testType,
            date: date,
            code: code,
            titleEn: title['en'] as String? ?? '',
            titleAr: title['ar'] as String? ?? '',
          ));
        }
      }
      return list;
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  /// GET /my-results/:id — returns single result detail.
  Future<MyResultDetail> getMyResultDetail({required String resultId, required String token}) async {
    try {
      final response = await _dio.get(
        '/my-results/$resultId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>? ?? {};
      final id = data['_id'] as String? ?? resultId;
      final dateMadeOn = data['date_made_on'] as String? ?? '';
      final date = _formatDate(dateMadeOn);
      final exam = data['exam'] as Map<String, dynamic>? ?? {};
      final examName = exam['name'] as Map<String, dynamic>? ?? {};
      final examNameEn = examName['en'] as String? ?? '';
      final testType = _normalizeTestType(examNameEn.isEmpty ? '' : examNameEn);
      final examResult = data['examResult'] as Map<String, dynamic>? ?? {};
      final title = examResult['title'] as Map<String, dynamic>? ?? {};
      final description = examResult['description'] as Map<String, dynamic>? ?? {};
      final strengths = _bilingualList(examResult['strengths']);
      final weaknesses = _bilingualList(examResult['weaknesses']);
      final fields = _bilingualList(examResult['fields']);
      final careers = _bilingualList(examResult['careers']);
      final developmentTips = _bilingualList(examResult['development_tips']);

      return MyResultDetail(
        id: id,
        testType: testType,
        date: date,
        examNameEn: examNameEn,
        examNameAr: examName['ar'] as String? ?? '',
        typeLabelEn: title['en'] as String? ?? '',
        typeLabelAr: title['ar'] as String? ?? '',
        descriptionEn: description['en'] as String? ?? '',
        descriptionAr: description['ar'] as String? ?? '',
        strengths: strengths,
        weaknesses: weaknesses,
        fields: fields,
        careers: careers,
        developmentTips: developmentTips,
      );
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  List<BilingualValue> _bilingualList(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((e) {
          if (e is! Map<String, dynamic>) return null;
          return BilingualValue(
            ar: e['value'] as String? ?? '',
            en: e['value_en'] as String? ?? '',
          );
        })
        .whereType<BilingualValue>()
        .toList();
  }

  /// GET /my-results/:id/pdf — returns PDF bytes. Saves to device and calls [onSuccess] with file path; on error calls [onError].
  Future<void> downloadResultPdf({
    required String resultId,
    required String token,
    required void Function(String filePath) onSuccess,
    required void Function(String message) onError,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        '/my-results/$resultId/pdf',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.bytes,
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        onError('result_downloadError');
        return;
      }
      final path = await _savePdfToDevice(resultId: resultId, bytes: bytes);
      if (path != null) {
        onSuccess(path);
      } else {
        onError('result_downloadError');
      }
    } on DioException catch (e) {
      final apiError = ApiErrorMapper.fromDio(e);
      ErrorHandler.showNetworkErrorAlert(apiError);
      onError(apiError.message);
    } catch (e) {
      final apiError = ApiErrorMapper.fromUnknown(e);
      ErrorHandler.showNetworkErrorAlert(apiError);
      onError(apiError.message);
    }
  }

  /// Saves PDF bytes to app documents directory. Returns file path or null on failure.
  static Future<String?> _savePdfToDevice({required String resultId, required List<int> bytes}) async {
    try {
      final dir = await _getPdfSaveDirectory();
      if (dir == null) return null;
      final fileName = 'Result_${resultId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static Future<Directory?> _getPdfSaveDirectory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/Results');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _formatDate(String iso) {
    if (iso.isEmpty) return '';
    try {
      final d = DateTime.tryParse(iso);
      if (d == null) return iso;
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}
