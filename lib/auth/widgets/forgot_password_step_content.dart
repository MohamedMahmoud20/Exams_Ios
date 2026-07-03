import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../common/main_text_field.dart';
import '../../services/helper/validators.dart';
import '../../utilities/text_style.dart';
import '../cubit/auth_cubit.dart';
import 'otp_input.dart';

/// Step content UI for forgot-password flow (email → OTP → new password).
class ForgotPasswordStepContent extends StatelessWidget {
  final AuthCubit cubit;
  final bool isRTL;
  final TextEditingController emailController;
  final TextEditingController newPasswordController;

  const ForgotPasswordStepContent({
    super.key,
    required this.cubit,
    required this.isRTL,
    required this.emailController,
    required this.newPasswordController,
  });

  @override
  Widget build(BuildContext context) {
    final step = cubit.forgotPasswordStep;
    final textDir = isRTL ? TextDirection.rtl : TextDirection.ltr;

    if (step == 1) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: 20.h, bottom: 10.h, left: 20.w, right: 20.w),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: blueColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(width: 0.3, color: greyTextColor),
              ),
              child: Row(
                textDirection: textDir,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: skyBg,
                    ),
                    child: Icon(Icons.mail_outline, size: 20.sp, color: skyColor),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'auth_enterEmailWeSendCode'.tr,
                      style: spaceStyle(12.sp, skyColor.withValues(alpha: .8), w: FontWeight.w500, height: 18 / 13),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15.h),
            MainTextField(
              label: 'auth_enterEmail'.tr,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
              inputFormatters: [LengthLimitingTextInputFormatter(Validators.emailTypingMaxLength)],
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 14.w, right: 14.w),
                child: Icon(Icons.mail_outline, size: 18.sp, color: mutedForeground),
              ),
            ),
          ],
        ),
      );
    }

    if (step == 2) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: gradientPrimary,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(LucideIcons.shieldCheck, size: 25.sp, color: whiteColor),
            ),
            SizedBox(height: 8.h),
            Text(
              'auth_enterOTP'.tr,
              style: spaceStyle(16.sp, foreground, w: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'auth_enterThe6DigitCodeSentToYourEmail'.tr,
              style: spaceStyle(12.sp, mutedForeground),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            OtpInput(
              value: cubit.forgotOtp,
              onChange: cubit.setForgotOtp,
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () => cubit.setForgotStep(1),
              child: Text(
                'auth_backToForgotPassword'.tr,
                style: spaceStyle(12.sp, mutedForeground, w: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (step == 3) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: 20.h, bottom: 10.h, left: 20.w, right: 20.w),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding:  EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
              decoration: BoxDecoration(
                color: blueColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(width: 0.3, color: greyTextColor),
              ),
              child: Row(
                textDirection: textDir,
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: primaryLight,
                    ),
                    child: Icon(LucideIcons.lock, size: 17.sp, color: mainColor),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'auth_enterNewPasswordSecure'.tr,
                      style: spaceStyle(11.sp, mainColor, w: FontWeight.w500, height: 18 / 13),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            MainTextField(
              label: 'auth_newPassword'.tr,
              controller: newPasswordController,
              isPassword: true,
              showPassword: cubit.showPassword,
              onTapEye: cubit.toggleShowPassword,
              validator: Validators.validatePassword,
              inputFormatters: [
                LengthLimitingTextInputFormatter(Validators.passwordTypingMaxLength),
              ],
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 14.w, right: 14.w),
                child: Icon(LucideIcons.lock, size: 15.sp, color: mutedForeground),
              ),
              onChange: (v) => cubit.setForgotNewPassword(v),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
