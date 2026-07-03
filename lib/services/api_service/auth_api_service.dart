import 'package:dio/dio.dart';
import 'dio_client_factory.dart';
import '../helper/api_error.dart';

class AuthApiService {
  AuthApiService() {
    _dio = DioClientFactory.create();
  }

  late final Dio _dio;

  void _throwIfFail(Map<String, dynamic> json) {
    if (json['status'] == 'fail') {
      throw ApiErrorMapper.fromResponseData(json, statusCode: 400);
    }
  }

  Map<String, dynamic> _mapTokenUser(Map<String, dynamic> json) {
    _throwIfFail(json);
    final token = json['token'] as String?;
    final data = json['data'] as Map<String, dynamic>?;
    if (token == null) throw ApiErrorMapper.fromMalformedResponse();
    return {'token': token, 'user': data?['user'], 'userType': data?['userType']};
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

  /// POST /user-auth/signup-send-otp
  /// Body: email, password, confirmPassword, name
  /// Returns: message on success
  Future<String> signupSendOtp({
    required String email,
    required String password,
    required String confirmPassword,
    required String name,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/signup-send-otp',
      data: {
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
        'name': name,
      },
    );
    final json = response.data as Map<String, dynamic>;
    _throwIfFail(json);
    return json['message'] as String? ?? '';
  });

  /// POST /user-auth/signup-verify-otp
  /// Body: email, otp (6 digits)
  /// Returns: { token, user, userType } on success
  Future<Map<String, dynamic>> signupVerifyOtp({
    required String email,
    required String otp,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/signup-verify-otp',
      data: {'email': email, 'otp': otp},
    );
    final json = response.data as Map<String, dynamic>;
    return _mapTokenUser(json);
  });

  /// POST /user-auth/login
  /// Body: email, password
  /// Returns: { token, user, userType } on success
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/login',
      data: {'email': email, 'password': password},
    );
    final json = response.data as Map<String, dynamic>;
    return _mapTokenUser(json);
  });

  /// POST /user-auth/login-firebase-google
  Future<Map<String, dynamic>> loginFirebaseGoogle({
    required String googleId,
    required String email,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/login-firebase-google',
      data: {'googleId': googleId, 'email': email.trim()},
    );
    return _mapTokenUser(response.data as Map<String, dynamic>);
  });

  /// POST /user-auth/register-firebase-google
  Future<Map<String, dynamic>> registerFirebaseGoogle({
    required String firstName,
    required String googleId,
    required String email,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/register-firebase-google',
      data: {
        'firstName': firstName.trim(),
        'googleId': googleId,
        'email': email.trim(),
      },
    );
    return _mapTokenUser(response.data as Map<String, dynamic>);
  });

  /// POST /user-auth/forgot-password-send-otp
  /// Body: email
  /// Returns: message on success
  Future<String> forgotPasswordSendOtp({required String email}) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/forgot-password-send-otp',
      data: {'email': email},
    );
    final json = response.data as Map<String, dynamic>;
    _throwIfFail(json);
    return json['message'] as String? ?? '';
  });

  /// POST /user-auth/forgot-password-verify-reset-otp
  /// Body: email, otp
  /// Returns: message on success
  Future<String> forgotPasswordVerifyOtp({
    required String email,
    required String otp,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/forgot-password-verify-reset-otp',
      data: {'email': email, 'otp': otp},
    );
    final json = response.data as Map<String, dynamic>;
    _throwIfFail(json);
    return json['message'] as String? ?? '';
  });

  /// POST /user-auth/reset-password
  /// Body: email, otp, newPassword, confirmPassword
  /// Returns: message on success
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async => _guard(() async {
    final response = await _dio.post(
      '/user-auth/reset-password',
      data: {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
    final json = response.data as Map<String, dynamic>;
    _throwIfFail(json);
    return json['message'] as String? ?? '';
  });

  /// PATCH /user-auth/change-password (requires Bearer token)
  /// Body: oldPassword, newPassword, confirmNewPassword
  /// Returns: { token, user, message } — save the new token
  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async => _guard(() async {
      final response = await _dio.patch(
        '/user-auth/change-password',
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      final data = json['data'] as Map<String, dynamic>?;
      return {
        'token': json['token'] as String?,
        'user': data?['user'],
        'message': json['message'] as String? ?? '',
      };
  });

  /// POST /user-auth/request-email-change (requires Bearer token)
  /// Body: newEmail
  /// Returns: message on success
  Future<String> requestEmailChange({
    required String token,
    required String newEmail,
  }) async => _guard(() async {
      final response = await _dio.post(
        '/user-auth/request-email-change',
        data: {'newEmail': newEmail},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      return json['message'] as String? ?? '';
  });

  /// POST /user-auth/logout (requires Bearer token)
  /// Returns: { status: "success", message: "Logged out successfully" }
  Future<String> logout({required String token}) async => _guard(() async {
      final response = await _dio.post(
        '/user-auth/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      return json['message'] as String? ?? '';
  });

  /// POST /user-auth/confirm-email-change (requires Bearer token)
  /// Body: newEmail, otp (6 digits)
  /// Returns: { token, user, message }
  Future<Map<String, dynamic>> confirmEmailChange({
    required String token,
    required String newEmail,
    required String otp,
  }) async => _guard(() async {
      final response = await _dio.post(
        '/user-auth/confirm-email-change',
        data: {'newEmail': newEmail, 'otp': otp},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final json = response.data as Map<String, dynamic>;
      _throwIfFail(json);
      final data = json['data'] as Map<String, dynamic>?;
      return {
        'token': json['token'] as String?,
        'user': data?['user'],
        'message': json['message'] as String? ?? '',
      };
  });
}
