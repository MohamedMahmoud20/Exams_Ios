import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../home/parent_page.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_functions.dart';
import '../../common/toast_helper.dart';
import '../cubit/auth_cubit.dart';
import '../state/auth_states.dart';
import '../widgets/auth_layout_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/otp_input.dart';

class SignupVerifyScreen extends StatefulWidget {
  final String name;
  final String email;
  final String password;

  const SignupVerifyScreen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  State<SignupVerifyScreen> createState() => _SignupVerifyScreenState();
}

class _SignupVerifyScreenState extends State<SignupVerifyScreen> {
  List<String> _otp = List.filled(6, '');

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSignupVerifySuccessState) {
            showToast('auth_accountCreated'.tr);
            RoutesManager.navigatorReplace(context, const ParentPage());
          }
        },
        builder: (context, state) {
          return Directionality(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              backgroundColor: background,
              body: Column(
                  children: [
                    const AuthLayoutHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'auth_enterOTP'.tr,
                              style: spaceStyle(20.sp, foreground, w: FontWeight.w700),
                              textAlign: isRTL ? TextAlign.right : TextAlign.left,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'auth_enterThe6DigitCodeSentToYourEmail'.tr,
                              style: spaceStyle(13.sp, mutedForeground),
                              textAlign: isRTL ? TextAlign.right : TextAlign.left,
                            ),
                            SizedBox(height: 24.h),
                            OtpInput(
                              value: _otp,
                              onChange: (v) => setState(() => _otp = v),
                            ),
                            SizedBox(height: 24.h),
                            GradientButton(
                              label: 'auth_verifyOtp'.tr,
                              loading: state is AuthLoadingState,
                              onPress: () {
                                AuthCubit.get(context).signupVerify(
                                  name: widget.name,
                                  email: widget.email,
                                  password: widget.password,
                                  otp: _otp.join(),
                                  onSuccess: () {},
                                  onError: (msg) {
                                    showToast(msg, isError: true);
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
        },
      ),
    );
  }
}

