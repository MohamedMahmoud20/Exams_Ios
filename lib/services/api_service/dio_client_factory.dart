import 'package:dio/dio.dart';

import '../helper/error_handler.dart';
import '../helper/shared_preferences.dart';
import 'api_config.dart';

bool _requestHasBearerToken(RequestOptions options) {
  final auth = options.headers['Authorization'] ?? options.headers['authorization'];
  if (auth == null) return false;
  final s = auth.toString().trim();
  return s.length > 7 && s.toLowerCase().startsWith('bearer ');
}

class DioClientFactory {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isArabic = await SharedPreference.getLocaleIsArabic();
          options.headers['Accept-Language'] = isArabic ? 'ar' : 'en';
          handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401 && _requestHasBearerToken(e.requestOptions)) {
            await ErrorHandler.handleUnauthorizedSession();
          }
          handler.next(e);
        },
      ),
    );
    return dio;
  }
}
