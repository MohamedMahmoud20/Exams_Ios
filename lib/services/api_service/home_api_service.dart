import 'package:dio/dio.dart';
import 'dio_client_factory.dart';
import '../helper/api_error.dart';

class HomeApiService {
  HomeApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  void _throwIfFail(Map<String, dynamic> json) {
    if (json['status'] == 'fail') {
      throw ApiErrorMapper.fromResponseData(json, statusCode: 400);
    }
  }

  /// GET /home. Returns the "data" map or null.
  Future<Map<String, dynamic>?> getHome({required String token}) async {
    try {
      final response = await _dio.get(
        '/home',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      return json['data'] as Map<String, dynamic>?;
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } catch (e) {
      throw ApiErrorMapper.fromUnknown(e);
    }
  }
}
