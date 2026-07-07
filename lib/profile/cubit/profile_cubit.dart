import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../services/api_service/auth_api_service.dart';
import '../../services/api_service/profile_api_service.dart';
import '../../services/helper/error_handler.dart';
import '../../services/helper/google_auth.dart';
import '../../services/helper/shared_preferences.dart';
import '../state/profile_states.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitialState());

  static ProfileCubit get(BuildContext context) => BlocProvider.of<ProfileCubit>(context);

  String currentTab = 'profile';
  Map<String, dynamic>? user;
  String scenario = 'returning';
  String loginMethod = '';
  Map<String, dynamic>? privacyPolicy;

  Future<void> loadUser() async {
    final token = await SharedPreference.getToken();
    await loadLoginMethod();
    if (token == null || token.isEmpty) {
      user = await SharedPreference.getUser();
      emit(ProfileUserLoadedState(user));
      return;
    }
    emit(ProfileUserLoadingState());
    try {
      final userData = await ProfileApiService().getMe(token: token);
      await SharedPreference.setUser(userData);
      user = userData;
      emit(ProfileUserLoadedState(user));
    } catch (e, st) {
      ErrorHandler.showNetworkErrorAlert(e);
      user = await SharedPreference.getUser();
      emit(ProfileUserLoadedState(user));
    }
  }

  Future<void> refresh() async {
    await loadUser();
    await loadScenario();
    if (currentTab == 'privacy') {
      await loadPrivacyPolicy();
    }
  }

  void setTab(String tab) {
    currentTab = tab;
    emit(ProfileTabChangedState(tab));
    if (tab == 'privacy' && privacyPolicy == null) {
      loadPrivacyPolicy();
    }
  }

  Future<void> loadPrivacyPolicy() async {
    emit(ProfilePrivacyPolicyLoadingState());
    try {
      final data = await ProfileApiService().getPrivacyPolicy();
      privacyPolicy = data;
      emit(ProfilePrivacyPolicyLoadedState(data));
    } catch (e) {
      emit(ProfilePrivacyPolicyErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> loadScenario() async {
    scenario = await SharedPreference.getScenario();
    emit(ProfileScenarioChangedState(scenario));
  }

  Future<void> logout() async {
    final token = await SharedPreference.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        await AuthApiService().logout(token: token);
      } catch (_) {
        // Clear local session even if API fails (e.g. token expired)
      }
    }
    await SharedPreference.logout();
    await GoogleAuthService.instance.signOut();
    await SharedPreference.setOnboarded();
    emit(ProfileLoggedOutState());
  }

  Future<void> deleteAccount() async {
    final token = await SharedPreference.getToken();
    emit(ProfileLoadingState());
    try {
      if (token != null && token.isNotEmpty) {
        await ProfileApiService().deleteMe(token: token);
      }
      await SharedPreference.deleteAccount();
      await SharedPreference.setOnboarded();
      emit(ProfileDeletedState());
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ProfileDeleteAccountErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    final token = await SharedPreference.getToken();
    if (token == null || token.isEmpty) {
      emit(ProfileUpdateNameErrorState('required_field'.tr));
      return;
    }
    emit(ProfileUpdateNameLoadingState());
    try {
      final message = await ProfileApiService().updateMe(token: token, name: trimmed);
      final userData = await ProfileApiService().getMe(token: token);
      await SharedPreference.setUser(userData);
      user = userData;
      emit(ProfileUpdateNameSuccessState(message.isNotEmpty ? message : 'more_editName'.tr));
    } catch (e, st) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ProfileUpdateNameErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> updateUserEmail(String email) async {
    await SharedPreference.updateUser({'email': email});
    user = await SharedPreference.getUser();
    emit(ProfileUserLoadedState(user));
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final token = await SharedPreference.getToken();
    if (token == null || token.isEmpty) {
      emit(ProfileChangePasswordErrorState('required_field'.tr));
      return;
    }
    emit(ProfileChangePasswordLoadingState());
    try {
      final result = await AuthApiService().changePassword(
        token: token,
        oldPassword: oldPassword,
        newPassword: newPassword,
        confirmNewPassword: confirmNewPassword,
      );
      await SharedPreference.saveTokenFromResponse(result);
      user = await SharedPreference.getUser();
      final message = result['message'] as String?;
      emit(ProfileChangePasswordSuccessState(
          message?.isNotEmpty == true ? message! : 'more_changePasswordTitle'.tr));
    } catch (e, st) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ProfileChangePasswordErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> sendEmailChangeOtp(String newEmail) async {
    final token = await SharedPreference.getToken();
    if (token == null || token.isEmpty) {
      emit(ProfileRequestEmailChangeErrorState('required_field'.tr));
      return;
    }
    emit(ProfileRequestEmailChangeLoadingState());
    try {
      final message = await AuthApiService().requestEmailChange(
        token: token,
        newEmail: newEmail.trim(),
      );
      emit(ProfileRequestEmailChangeSuccessState(
          message.isNotEmpty ? message : 'more_changeEmailInfo'.tr));
    } catch (e, st) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ProfileRequestEmailChangeErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> confirmEmailChange(String newEmail, String otp) async {
    final token = await SharedPreference.getToken();
    if (token == null || token.isEmpty) {
      emit(ProfileConfirmEmailChangeErrorState('required_field'.tr));
      return;
    }
    if (otp.length != 6) {
      emit(ProfileConfirmEmailChangeErrorState('auth_otpTypeLeftToRight'.tr));
      return;
    }
    emit(ProfileConfirmEmailChangeLoadingState());
    try {
      final result = await AuthApiService().confirmEmailChange(
        token: token,
        newEmail: newEmail.trim(),
        otp: otp,
      );
      await SharedPreference.saveTokenFromResponse(result);
      user = await SharedPreference.getUser();
      final message = result['message'] as String?;
      emit(ProfileConfirmEmailChangeSuccessState(
          message?.isNotEmpty == true ? message! : 'more_changeEmail'.tr));
    } catch (e, st) {
      ErrorHandler.showNetworkErrorAlert(e);
      emit(ProfileConfirmEmailChangeErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> setScenario(String value) async {
    await SharedPreference.setScenario(value);
    scenario = value;
    emit(ProfileScenarioChangedState(scenario));
  }

  Future<void> loadLoginMethod() async {
    loginMethod = (await SharedPreference.getLoginMethod()) ?? 'email';
  }

  Future<void> setLocale(String languageCode) async {
    await SharedPreference.setLocaleIsArabic(languageCode == 'ar');
    Get.updateLocale(Locale(languageCode));
    emit(ProfileLocaleChangedState(languageCode));
  }

  String get displayName {
    final name = user?['name']?.toString() ?? '';
    if (['User', 'Apple User'].contains(name)) return '---';
    return name.isEmpty ? '-----' : name;
  }

  String get displayEmail {
    return user?['email']?.toString() ?? '---';
  }

  String get displayLoginMethod {
    final method = loginMethod.toLowerCase();
    if (method == 'google') return 'auth_google'.tr;
    if (method == 'apple') return 'auth_apple'.tr;
    return 'auth_email'.tr;
  }
}
