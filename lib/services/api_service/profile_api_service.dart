// ignore_for_file: avoid_print

import 'package:dio/dio.dart';
import 'dio_client_factory.dart';
import '../helper/api_error.dart';

class ProfileApiService {
  ProfileApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  void _throwIfFail(Map<String, dynamic> json) {
    if (json['status'] == 'fail') {
      throw ApiErrorMapper.fromResponseData(json, statusCode: 400);
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }

  /// GET /users/me (requires Bearer token)
  /// Returns: current user { _id, name, email }
  Future<Map<String, dynamic>> getMe({required String token}) async => _guard(() async {
      final response = await _dio.get(
        '/users/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      final data = json['data'] as Map<String, dynamic>?;
      final user = data?['user'] as Map<String, dynamic>?;
      if (user == null) throw ApiErrorMapper.fromMalformedResponse();
      return user;
  });

  /// PATCH /users/me (requires Bearer token)
  /// Body: { name } — name 2–30 chars, email cannot be changed here
  /// Returns: message on success
  Future<String> updateMe({required String token, required String name}) async => _guard(() async {
      final response = await _dio.patch(
        '/users/me',
        data: {'name': name},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      return json['message'] as String? ?? '';
  });

  /// DELETE /users/me (requires Bearer token)
  /// Returns: message on success
  Future<String> deleteMe({required String token}) async => _guard(() async {
      final response = await _dio.delete(
        '/users/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      return json['message'] as String? ?? '';
  });

  /// GET /policies/privacy-policy
  Future<Map<String, dynamic>> getPrivacyPolicy() async => _guard(() async {
    final response = await _dio.get('/policies/privacy-policy');
    final json = response.data as Map<String, dynamic>;
    _throwIfFail(json);
    return json['data'] as Map<String, dynamic>;
  });
}
