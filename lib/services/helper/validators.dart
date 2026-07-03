import 'package:get/get.dart';

class Validators {
  static const int passwordMinLength = 8;
  static const int passwordMaxLength = 25;
  static const int passwordTypingMaxLength = passwordMaxLength + 1;
  static const int nameMinLength = 3;
  static const int nameMaxLength = 30;
  static const int nameTypingMaxLength = nameMaxLength + 1;

  static final RegExp _emailRegExp = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',);

  /// Max 50 characters. Format: a@a.a
  static const int emailMaxLength = 50;
  static const int emailTypingMaxLength = emailMaxLength + 1;

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr;
    }
    final trimmed = value.trim();
    if (trimmed.length > emailMaxLength) {
      return 'email_max_50'.tr;
    }
    if (!_emailRegExp.hasMatch(trimmed)) {
      return 'invalid_email'.tr;
    }
    return null;
  }

  static String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'required_field'.tr;
    }
    if (value.length < passwordMinLength) {
      return 'password_too_short'.tr;
    }
    if (value.length > passwordMaxLength) {
      return 'password_too_long'.tr;
    }
    return null;
  }

  static String? validateConfirmPassword(String password, String? value) {
    if (value == null || value.isEmpty) {
      return 'required_field'.tr;
    }
    if (value.length < passwordMinLength) {
      return 'password_too_short'.tr;
    }
    if (value.length > passwordMaxLength) {
      return 'password_too_long'.tr;
    }
    if (value != password) {
      return 'passwords_dont_match'.tr;
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr;
    }
    if (value.trim().length < nameMinLength) {
      return 'name_min_length'.tr;
    }
    if (value.trim().length > nameMaxLength) {
      return 'name_max_length'.tr;
    }
    return null;
  }
}