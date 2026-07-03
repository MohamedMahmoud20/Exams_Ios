import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/widgets/auth_header.dart';
import '../../auth/widgets/gradient_button.dart';
import '../../common/main_text_field.dart';
import '../../common/toast_helper.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/text_style.dart';
import '../../services/helper/validators.dart';
import '../cubit/profile_cubit.dart';
import '../state/profile_states.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _showOld = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _didAttemptSubmit = false;

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit(ProfileCubit cubit) {
    setState(() => _didAttemptSubmit = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    cubit.changePassword(
      oldPassword: _oldController.text,
      newPassword: _newController.text,
      confirmNewPassword: _confirmController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final cubit = ProfileCubit.get(context);

    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileChangePasswordSuccessState) {
          showToast(state.message);
          RoutesManager.pop(context);
        }
        if (state is ProfileChangePasswordErrorState) {
          showToast(state.message, isError: true);
        }
      },
      child: Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: background,
          body: Form(
              key: _formKey,
              autovalidateMode: _didAttemptSubmit ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AuthHeader(
                      title: 'more_changePassword'.tr,
                      onBack: () => RoutesManager.pop(context),
                      leadingIcon: LucideIcons.keyRound,
                    ),
                    SizedBox(height: 15.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          _InfoCard(
                            title: 'more_changePasswordTitle'.tr,
                            subtitle: 'more_changePasswordDesc'.tr,
                            icon: LucideIcons.shieldCheck,
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            padding: EdgeInsets.only(
                                left: 16.w, right: 16.w, top: 12.h, bottom: 12.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15.r),
                              border: Border.all(
                                  color: greyTextColor.withValues(alpha: .2)),
                            ),
                            child: Column(
                              children: [
                                MainTextField(
                                  isHeaderText: true,
                                  headerText: 'more_oldPassword'.tr,
                                  label: 'more_oldPassword'.tr,
                                  controller: _oldController,
                                  isPassword: true,
                                  showPassword: _showOld,
                                  onTapEye: () =>
                                      setState(() => _showOld = !_showOld),
                                  validator: Validators.validatePassword,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                      Validators.passwordTypingMaxLength,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.h),
                                Divider(
                                    height: 1,
                                    color: greyTextColor.withValues(alpha: .1)),
                                SizedBox(height: 5.h),
                                MainTextField(
                                  isHeaderText: true,
                                  headerText: 'new_password'.tr,
                                  label: 'new_password'.tr,
                                  controller: _newController,
                                  isPassword: true,
                                  showPassword: _showNew,
                                  onTapEye: () =>
                                      setState(() => _showNew = !_showNew),
                                  validator: Validators.validatePassword,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                      Validators.passwordTypingMaxLength,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.h),
                                MainTextField(
                                  isHeaderText: true,
                                  headerText: 'auth_confirmPassword'.tr,
                                  label: 'auth_confirmPassword'.tr,
                                  controller: _confirmController,
                                  isPassword: true,
                                  showPassword: _showConfirm,
                                  onTapEye: () =>
                                      setState(() => _showConfirm = !_showConfirm),
                                  validator: (v) => Validators.validateConfirmPassword(_newController.text, v),
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                      Validators.passwordTypingMaxLength,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(height: 1, thickness: 0.3),
              BlocBuilder<ProfileCubit, ProfileState>(
                buildWhen: (_, state) => state is ProfileChangePasswordLoadingState || state is ProfileChangePasswordSuccessState || state is ProfileChangePasswordErrorState,
                builder: (context, state) {
                  final loading = state is ProfileChangePasswordLoadingState;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    child: GradientButton(
                      label: 'more_changePassword'.tr,
                      onPress: loading ? null : () => _submit(cubit),
                      loading: loading,
                      icon: Icon(Icons.check_circle_outline, color: whiteColor, size: 16.sp),
                    ),
                  );
                },
              ),
              SizedBox(height: 15.h,)
            ]
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        // gradient: LinearGradient(
        //   colors: gradientHero,
        //   begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
        //   end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        // ),
        color: mainColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -35,
            left: isRTL ? null : 250.w,
            right: isRTL ? 250.w : null,
            child: Container(
                width: 100.w,
                height: 100.w,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: white10)),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: white20,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, color: whiteColor, size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: WhiteTitle.display5(context)
                            .copyWith(fontSize: 14.sp),
                        textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      ),
                      Text(
                        subtitle,
                        style: GreyLabel.display5(context).copyWith(
                          color: white70,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
