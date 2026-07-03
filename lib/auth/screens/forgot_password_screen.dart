// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_functions.dart';
import '../../common/toast_helper.dart';
import '../cubit/auth_cubit.dart';
import '../state/auth_states.dart';
import '../widgets/auth_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/otp_input.dart';
import '../widgets/step_indicator.dart';
import '../widgets/forgot_password_step_content.dart';
import '../widgets/forgot_password_step_action.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _didAttemptSubmit = false;

  @override
  void initState() {
    super.initState();
    loadLastEmailIntoField(context, _emailController, setState);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthResetPasswordSuccessState) {
            showToast('auth_passwordChanged'.tr);
            RoutesManager.navigatorReplace(context, const LoginScreen());
          }
        },
        builder: (context, state) {
          final authCubit = AuthCubit.get(context);
          final step = authCubit.forgotPasswordStep;
          final stepLabels = [
            'auth_stepEmail'.tr,
            'auth_stepVerify'.tr,
            'auth_stepPassword'.tr,
          ];
          String btnLabel;
          if (step == 1) btnLabel = 'auth_sendOtp'.tr;
          else if (step == 2) btnLabel = 'auth_verifyOtp'.tr;
          else btnLabel = 'auth_resetPassword'.tr;

          return Directionality(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              backgroundColor: background,
              body: Column(
                  children: [
                    AuthHeader(title: 'auth_forgotPassword'.tr, onBack: () => RoutesManager.pop(context),),
                    StepIndicator(steps: stepLabels, current: step),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _didAttemptSubmit ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          child: ForgotPasswordStepContent(
                            cubit: authCubit,
                            isRTL: isRTL,
                            emailController: _emailController,
                            newPasswordController: _newPasswordController,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: 1.5,
                      margin: EdgeInsets.symmetric(horizontal: 5.w),
                      decoration: BoxDecoration(
                        color: borderColor,
                      )
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 24.h),
                      child: GradientButton(
                        label: btnLabel,
                        loading: state is AuthLoadingState,
                        onPress: () {
                          setState(() => _didAttemptSubmit = true);
                          forgotPasswordStepAction(context, _formKey, authCubit, _emailController, _newPasswordController);
                        },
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
