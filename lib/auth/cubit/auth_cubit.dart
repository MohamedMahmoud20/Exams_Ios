import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../services/api_service/auth_api_service.dart';
import '../../services/helper/error_handler.dart';
import '../../services/helper/google_auth.dart';
import '../../services/helper/shared_preferences.dart';
import '../state/auth_states.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitialState());

  static AuthCubit get(BuildContext context) => BlocProvider.of<AuthCubit>(context);

  final AuthApiService _api = AuthApiService();

  bool showPassword = false;
  final int forgotPasswordStepCount = 3;
  int forgotPasswordStep = 1;
  List<String> forgotOtp = List.filled(6, '');
  String forgotEmail = '';
  String forgotNewPassword = '';

  void toggleShowPassword() {
    showPassword = !showPassword;
    emit(AuthInitialState());
  }

  void setForgotStep(int step) {
    if (step < 1 || step > forgotPasswordStepCount) return;
    forgotPasswordStep = step;
    emit(AuthForgotStepChangedState(step));
  }

  void setForgotOtp(List<String> value) {
    forgotOtp = List.from(value);
    emit(AuthForgotStepChangedState(forgotPasswordStep));
  }

  void setForgotEmail(String value) {
    forgotEmail = value;
  }

  void setForgotNewPassword(String value) {
    forgotNewPassword = value;
  }

  Future<void> login({
    required String email,
    required String password,
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    emit(AuthLoadingState());
    try {
      final res = await _api.login(email: email.trim(), password: password);
      await SharedPreference.saveTokenFromResponse(res, provider: 'email');
      await SharedPreference.setLastLoginEmail(email.trim());
      emit(AuthLoginSuccessState());
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  Future<void> signupSendOtp({
    required String name,
    required String email,
    required String password,
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    emit(AuthLoadingState());
    try {
      await _api.signupSendOtp(
        email: email.trim(),
        password: password,
        confirmPassword: password,
        name: name.trim(),
      );
      emit(AuthSignupNavigateToVerifyState(
        name: name.trim(),
        email: email.trim(),
        password: password,
      ));
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  void signupSubmit({
    required String name,
    required String email,
    required String password,
    required VoidCallback onValidationError,
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.isEmpty) {
      onValidationError();
      return;
    }
    signupSendOtp(
      name: trimmedName,
      email: trimmedEmail,
      password: password,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  Future<void> signupVerify({
    required String name,
    required String email,
    required String password,
    required String otp,
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    if (email.isEmpty) {
      onError('auth_enterEmailWeSendCode'.tr);
      return;
    }
    final otpStr = otp.trim();
    if (otpStr.length != 6) {
      onError('auth_enterThe6DigitCodeSentToYourEmail'.tr);
      return;
    }
    emit(AuthLoadingState());
    try {
      final res = await _api.signupVerifyOtp(email: email, otp: otpStr);
      await SharedPreference.saveTokenFromResponse(res, provider: 'email');
      emit(AuthSignupVerifySuccessState());
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  Future<void> googleSignIn({required void Function(String) onError}) async {
    await _googleAuthBackend(
      onError: onError,
      apiCall: (googleId, email, firstName) =>  _api.loginFirebaseGoogle(googleId: googleId, email: email),
    );
  }

  /// Sign-up screen: same Google flow, backend creates the account.
  Future<void> googleRegister({required void Function(String) onError}) async {
    await _googleAuthBackend(
      onError: onError,
      apiCall: (googleId, email, firstName) => _api.registerFirebaseGoogle(
        firstName: firstName,
        googleId: googleId,
        email: email,
      ),
    );
  }

  Future<void> _googleAuthBackend({
    required void Function(String) onError,
    required Future<Map<String, dynamic>> Function(
      String googleId,
      String email,
      String firstName,
    ) apiCall,
  }) async {
    final g = await GoogleAuthService.instance.signInWithGoogle();
    if (g == null) return onError('unexpected_error'.tr);
    final googleId = '${g['id']}'.trim();
    final email = '${g['email']}'.trim();
    if (googleId.isEmpty || email.isEmpty) return onError('required_field'.tr);
    var firstName = '${g['displayName']}'.trim();
    if (firstName.isEmpty) {
      final at = email.indexOf('@');
      firstName = at > 0 ? email.substring(0, at) : 'User';
    }

    emit(AuthLoadingState());
    try {
      final res = await apiCall(googleId, email, firstName);
      await SharedPreference.saveTokenFromResponse(res, provider: 'google');
      await SharedPreference.setLastLoginEmail(email);
      emit(AuthLoginSuccessState());
    } catch (e) {
      try {
        await GoogleAuthService.instance.signOut();
      } catch (_) {}
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(e is DioException ? ErrorHandler.handleError(e) : e is Exception ? _message(e) : 'unexpected_error'.tr);
    }
  }

  Future<void> socialLogin({
    required String provider,
    required String name,
    required String email,
    required VoidCallback onSuccess,
  }) async {
    emit(AuthLoadingState());
    try {
      await SharedPreference.setLoginMethod(provider);
      await SharedPreference.setUser({
        'name': name,
        'email': email,
        'provider': provider,
      });
      emit(AuthLoginSuccessState());
      onSuccess();
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
    }
  }

  /// Step 1: call API then move to step 2 on success
  Future<void> forgotPasswordSendOtpRequest({
    required String email,
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    if (email.trim().isEmpty) {
      onError('auth_enterEmail'.tr);
      return;
    }
    emit(AuthLoadingState());
    try {
      await _api.forgotPasswordSendOtp(email: email.trim());
      setForgotEmail(email.trim());
      setForgotStep(2);
      emit(AuthForgotStepChangedState(2));
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  void forgotPasswordSendOtp() {
    setForgotStep(2);
  }

  /// Step 2: verify OTP via API then move to step 3 on success
  Future<void> forgotPasswordVerifyOtpRequest({
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    final otpStr = forgotOtp.join().trim();
    if (otpStr.length != 6) {
      onError('auth_enterThe6DigitCodeSentToYourEmail'.tr);
      return;
    }
    emit(AuthLoadingState());
    try {
      await _api.forgotPasswordVerifyOtp(email: forgotEmail, otp: otpStr);
      setForgotStep(3);
      emit(AuthForgotStepChangedState(3));
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  void forgotPasswordVerifyOtp() {
    setForgotStep(3);
  }

  Future<void> forgotPasswordReset({
    required VoidCallback onSuccess,
    required void Function(String) onError,
  }) async {
    final otpStr = forgotOtp.join().trim();
    if (otpStr.length != 6) {
      onError('auth_enterThe6DigitCodeSentToYourEmail'.tr);
      return;
    }
    if (forgotNewPassword.length < 8 || forgotNewPassword.length > 25) {
      onError('password_too_short'.tr);
      return;
    }
    emit(AuthLoadingState());
    try {
      await _api.resetPassword(
        email: forgotEmail,
        otp: otpStr,
        newPassword: forgotNewPassword,
        confirmPassword: forgotNewPassword,
      );
      emit(AuthResetPasswordSuccessState());
      onSuccess();
    } on DioException catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(ErrorHandler.handleError(e));
    } on Exception catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(AuthErrorState());
      onError(_message(e));
    }
  }

  String _message(Exception e) {
    final s = e.toString();
    if (s.startsWith('Exception: ')) return s.substring(11);
    return s;
  }
}
