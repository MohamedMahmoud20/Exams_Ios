import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/toast_helper.dart';
import '../cubit/auth_cubit.dart';

/// Runs the appropriate action for the current forgot-password step (send OTP, verify OTP, or reset password).
void forgotPasswordStepAction(
  BuildContext context,
  GlobalKey<FormState> formKey,
  AuthCubit cubit,
  TextEditingController emailController,
  TextEditingController newPasswordController,
) {
  final step = cubit.forgotPasswordStep;
  if (step == 1 || step == 3) {
    if (!(formKey.currentState?.validate() ?? false)) return;
  }
  if (step == 1) {
    cubit.forgotPasswordSendOtpRequest(
      email: emailController.text.trim(),
      onSuccess: () => showToast('auth_otpSent'.tr),
      onError: (msg) => showToast(msg, isError: true),
    );
  } else if (step == 2) {
    cubit.forgotPasswordVerifyOtpRequest(
      onSuccess: () {},
      onError: (msg) => showToast(msg, isError: true),
    );
  } else {
    cubit.setForgotNewPassword(newPasswordController.text);
    cubit.forgotPasswordReset(
      onSuccess: () {},
      onError: (msg) => showToast(msg, isError: true),
    );
  }
}
