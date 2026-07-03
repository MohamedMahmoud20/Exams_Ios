import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../auth/widgets/auth_header.dart';
import '../../auth/widgets/gradient_button.dart';
import '../../common/main_text_field.dart';
import '../../common/svg_image_widget.dart';
import '../../common/toast_helper.dart';
import '../../app_manager/local_data.dart';
import '../../home/cubit/home_cubit.dart';
import '../../utilities/app_functions.dart';
import '../../app_manager/routes_manager.dart';
import '../../services/helper/shared_preferences.dart';
import '../../services/helper/validators.dart';
import '../../utilities/text_style.dart';
import '../cubit/profile_cubit.dart';
import '../state/profile_states.dart';

class EditNameScreen extends StatefulWidget {
  final HomeCubit? homeCubit;

  const EditNameScreen({super.key, this.homeCubit});

  @override
  State<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends State<EditNameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _initialName = '';
  bool _didAttemptSubmit = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await SharedPreference.getUser();
    final name = user?['name']?.toString() ?? '';
    final displayName = ['User', 'Apple User'].contains(name) || name.isEmpty ? '-----' : name;
    _initialName = displayName;
    _nameController.text = displayName;
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _didAttemptSubmit = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    ProfileCubit.get(context).updateUserName(name);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdateNameSuccessState) {
          final updatedName = _nameController.text.trim();
          if (updatedName.isNotEmpty) {
            final cubit = widget.homeCubit;
            if (cubit != null) {
              cubit.updateUserNameLive(updatedName);
            }
          }
          showToast(state.message.isNotEmpty ? state.message : 'more_nameUpdated'.tr);
          if (context.mounted) RoutesManager.pop(context);
        }
        if (state is ProfileUpdateNameErrorState) {
          showToast(state.message, isError: true);
        }
      },
      buildWhen: (_, state) =>
          state is ProfileUpdateNameLoadingState ||
          state is ProfileUpdateNameErrorState ||
          state is ProfileInitialState ||
          state is ProfileUserLoadedState,
      builder: (context, state) {
        final loading = state is ProfileUpdateNameLoadingState;
        return Directionality(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: background,
            body: Form(
                key: _formKey,
                autovalidateMode: _didAttemptSubmit ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                child: Column(
                  children: [
                    AuthHeader(
                      title: 'more_editName'.tr,
                      onBack: () => RoutesManager.pop(context),
                      leadingIcon: Icons.person_outline,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          _InfoCard(
                            title: 'more_editNameTitle'.tr,
                            subtitle: 'more_editNameDesc'.tr,
                            icon: Icons.person_outline,
                          ),
                          SizedBox(height: 24.h),
                          Container(
                            padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h, bottom: 0.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15.r),
                              border: Border.all(color: greyTextColor.withValues(alpha: .2)),
                            ),
                            child: MainTextField(
                              isHeaderText: true,
                              headerText: 'auth_name'.tr,
                              controller: _nameController,
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return 'more_nameRequired'.tr;
                                return Validators.validateName(t);
                              },
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(Validators.nameTypingMaxLength),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Divider(height: 1,thickness: .2,),
                Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child: GradientButton(
                  label: 'common_save'.tr,
                  onPress: _save,
                  loading: loading,
                  icon: Icon(Icons.check_circle_outline, color: whiteColor, size: 15.sp),
                ),
                ),
                SizedBox(height: 15.h,)
              ],
            ),
          ));
      },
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
        gradient: LinearGradient(
          colors: gradientHero,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -35,
            left: isRTL ? null : 250.w,
            right: isRTL ? 250.w : null,
            child: Container(width: 100.w, height: 100.w, decoration: BoxDecoration(shape: BoxShape.circle, color: white10,),),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  padding: icon == Icons.person_outline ? EdgeInsets.all(10.w) : EdgeInsets.all(0.w),
                  decoration: BoxDecoration(
                    color: white20,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child:
                  icon == Icons.person_outline ? svgPictureWidget(iconName: "user", iconSize: 15) :
                  Icon(icon, color: whiteColor, size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: WhiteTitle.display5(context).copyWith(fontSize: 13.sp),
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
      )
    );
  }
}
