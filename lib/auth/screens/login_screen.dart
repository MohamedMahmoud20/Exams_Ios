import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../home/parent_page.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_functions.dart';
import '../../common/main_text_field.dart';
import '../../common/toast_helper.dart';
import '../../services/helper/validators.dart';
import '../cubit/auth_cubit.dart';
import '../state/auth_states.dart';
import '../widgets/auth_layout_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/social_buttons.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _didAttemptSubmit = false;

  @override
  void initState() {
    super.initState();
    loadLastEmailIntoField(context, _emailController, setState);
  }


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoginSuccessState) {
            showToast('auth_welcomeBack'.tr);
            RoutesManager.navigatorReplace(context, const ParentPage());
          }
        },
        builder: (context, state) {
          final authCubit = AuthCubit.get(context);
          return Directionality(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              backgroundColor: background,
              body: Column(
                children: [
                  const AuthLayoutHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(24.w, 25.h, 24.w, 24.h),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _didAttemptSubmit ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'auth_logIn'.tr,
                              style: spaceStyle(17.sp, foreground, w: FontWeight.w700),
                              textAlign: isRTL ? TextAlign.right : TextAlign.left,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'auth_signInSub'.tr,
                              style: spaceStyle(11.sp, mutedForeground),
                              textAlign: isRTL ? TextAlign.right : TextAlign.left,
                            ),
                            SizedBox(height: 20.h),
                            MainTextField(
                              label: 'auth_email'.tr,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.validateEmail,
                              inputFormatters: [LengthLimitingTextInputFormatter(Validators.emailTypingMaxLength)],
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(left: 14.w, right: 14.w),
                                child: Icon(Icons.mail_outline, size: 16.sp, color: mutedForeground),
                              ),
                            ),
                            SizedBox(height: 5.h),
                            MainTextField(
                              label: 'auth_password'.tr,
                              controller: _passwordController,
                              isPassword: true,
                              showPassword: authCubit.showPassword,
                              onTapEye: authCubit.toggleShowPassword,
                              validator: Validators.validatePassword,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(Validators.passwordTypingMaxLength),
                              ],
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(left: 14.w, right: 14.w),
                                child: Icon(LucideIcons.lock, size: 15.sp, color: mutedForeground),
                              ),
                            ),
                            Align(
                              alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
                              child: GestureDetector(
                                onTap: () => RoutesManager.navigatorPush(context, const ForgotPasswordScreen()),
                                child: Text(
                                  'auth_forgotPassword'.tr,
                                  style: spaceStyle(11.sp, mainColor, w: FontWeight.w600),
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            GradientButton(
                              label: 'auth_logIn'.tr,
                              loading: state is AuthLoadingState,
                              icon: Icon(
                                 Icons.arrow_forward,
                                size: 16.sp,
                                color: whiteColor,
                              ),
                              onPress: () async {
                                setState(() => _didAttemptSubmit = true);
                                if (!_formKey.currentState!.validate()) return;
                                await authCubit.login(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text,
                                  onSuccess: () {},
                                  onError: (msg) => showToast(msg, isError: true),
                                );
                              },
                            ),
                            // SizedBox(height: 20.h),
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.center,
                            //   children: [
                            //     Expanded(child: Container(height: 1, color: borderColor)),
                            //     Padding(
                            //       padding: EdgeInsets.symmetric(horizontal: 12.w),
                            //       child: Text(
                            //         'auth_orContinueWith'.tr,
                            //         style: spaceStyle(12.sp, mutedForeground, w: FontWeight.w500),
                            //       ),
                            //     ),
                            //     Expanded(child: Container(height: 1, color: borderColor)),
                            //   ],
                            // ),
                            // SizedBox(height: 20.h),
                            // SocialButtons(
                            //   onGoogle: () => authCubit.googleSignIn(
                            //     onError: (msg) => showToast(msg, isError: true),
                            //   ),
                            //   onApple: () async {
                            //     await authCubit.socialLogin(
                            //       provider: 'apple',
                            //       name: 'Apple User',
                            //       email: 'user@icloud.com',
                            //       onSuccess: () {
                            //         showToast('auth_signedInApple'.tr);
                            //         RoutesManager.navigatorReplace(context, const ParentPage());
                            //       },
                            //     );
                            //   },
                            // ),
                            SizedBox(height: 20.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('auth_noAccount'.tr, style: spaceStyle(14.sp, mutedForeground),),
                                SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () => RoutesManager.navigatorPush(context, const SignupScreen()),
                                  child: Text('auth_signUp'.tr, style: spaceStyle(13.sp, mainColor, w: FontWeight.w600),),
                                ),
                              ],
                            ),
                          ],
                        ),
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

