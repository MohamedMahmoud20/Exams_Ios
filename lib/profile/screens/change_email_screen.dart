import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/widgets/auth_header.dart';
import '../../auth/widgets/gradient_button.dart';
import '../../auth/widgets/otp_input.dart';
import '../../auth/widgets/step_indicator.dart';
import '../../common/clickable_widget.dart';
import '../../common/main_text_field.dart';
import '../../common/toast_helper.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../app_manager/routes_manager.dart';
import '../../services/helper/validators.dart';
import '../../utilities/text_style.dart';
import '../cubit/profile_cubit.dart';
import '../state/profile_states.dart';
import '../widgets/change_email/info_card.dart';

class ChangeEmailScreen extends StatelessWidget {
  const ChangeEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ChangeEmailScreenBody();
  }
}

class _ChangeEmailScreenBody extends StatefulWidget {
  const _ChangeEmailScreenBody();

  @override
  State<_ChangeEmailScreenBody> createState() => _ChangeEmailScreenBodyState();
}

class _ChangeEmailScreenBodyState extends State<_ChangeEmailScreenBody> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  int _step = 1;
  List<String> _otpValue = List.filled(6, '');
  bool _didAttemptSubmit = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleError(String message) {
    final msg = message.trim().isEmpty ? 'An error occurred.' : message;
    showToast(msg, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final cubit = ProfileCubit.get(context);

    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileRequestEmailChangeSuccessState) {
          showToast(state.message);
          setState(() => _step = 2);
        }
        if (state is ProfileRequestEmailChangeErrorState) {
          _handleError(state.message);
        }
        if (state is ProfileConfirmEmailChangeSuccessState) {
          showToast(state.message);
          RoutesManager.pop(context);
        }
        if (state is ProfileConfirmEmailChangeErrorState) {
          _handleError(state.message);
        }
      },
      child: Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: background,
          body: SingleChildScrollView(
              child: Form(
                key: _formKey,
                autovalidateMode: _didAttemptSubmit ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(
                      title: 'more_changeEmail'.tr,
                      onBack: () => RoutesManager.pop(context),
                      leadingIcon: Icons.email_outlined,
                    ),
                    SizedBox(height: 5.h),
                    StepIndicator(
                      steps: ['more_newEmail'.tr, 'more_verify'.tr],
                      current: _step,
                    ),
                    SizedBox(height: 5.h),
                    if (_step == 1) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(color: skyColor.withOpacity(0.2)),
                              ),
                              padding:  EdgeInsets.symmetric(horizontal: 15.w,vertical: 5.h),
                              child: Column(
                                children: [
                                  SizedBox(height: 10.h,),
                                  InfoCardWidget(
                                    text: 'more_changeEmailInfo'.tr,
                                    icon: Icons.email_outlined,
                                  ),
                                  SizedBox(height: 10.h),
                                  MainTextField(
                                    isHeaderText: true,
                                    headerText: 'auth_email'.tr,
                                    label: 'example_email'.tr,
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: Validators.validateEmail,
                                    inputFormatters: [LengthLimitingTextInputFormatter(Validators.emailTypingMaxLength)],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 30.h),
                          ],
                        ),
                      )
                    ]
                    else ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: ClickableWidget(
                          onTap: (){
                            FocusManager.instance.primaryFocus?.unfocus();
                            },
                          child: Container(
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
                                  length: 6,
                                  value: _otpValue,
                                  onChange: (v) => setState(() => _otpValue = v),
                                ),
                                SizedBox(height: 16.h),
                                GestureDetector(
                                  onTap: () => setState(() => _step = 1),
                                  child: Text(
                                    'more_backToChangeEmail'.tr,
                                    style: spaceStyle(12.sp, mutedForeground, w: FontWeight.w500),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(height: 1,thickness: .2,),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child:
                _step == 1 ?
                BlocBuilder<ProfileCubit, ProfileState>(
                  buildWhen: (_, state) =>
                  state is ProfileRequestEmailChangeLoadingState || state is ProfileRequestEmailChangeSuccessState || state is ProfileRequestEmailChangeErrorState,
                  builder: (context, state) {
                    final loading = state is ProfileRequestEmailChangeLoadingState;
                    return GradientButton(
                      label: 'more_sendOtp'.tr,
                      onPress: loading ? null : () {
                        setState(() => _didAttemptSubmit = true);
                        if (_formKey.currentState?.validate() ?? false) {
                          cubit.sendEmailChangeOtp(_emailController.text.trim());
                        }
                      },
                      loading: loading,
                    );
                  },
                ):
                BlocBuilder<ProfileCubit, ProfileState>(
                  buildWhen: (_, state) =>
                  state is ProfileConfirmEmailChangeLoadingState ||
                      state is ProfileConfirmEmailChangeSuccessState ||
                      state is ProfileConfirmEmailChangeErrorState,
                  builder: (context, state) {
                    final loading =
                    state is ProfileConfirmEmailChangeLoadingState;
                    return GradientButton(
                      label: 'more_verifyOtp'.tr,
                      onPress: loading
                          ? null
                          : () {
                        final code = _otpValue.join();
                        cubit.confirmEmailChange(
                          _emailController.text.trim(),
                          code,
                        );
                      },
                      loading: loading,
                    );
                  },
                ),

              ),
              SizedBox(height: 15.h,)
            ],
          ),

        ),
      ),
    );
  }
}
