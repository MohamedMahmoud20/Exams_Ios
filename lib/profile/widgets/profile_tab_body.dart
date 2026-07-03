import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../home/cubit/home_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../screens/edit_name_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/change_email_screen.dart';
import 'profile_hero_card.dart';
import 'section_card.dart';
import 'settings_row.dart';

class ProfileTabBody extends StatelessWidget {
  final String displayName;
  final String displayEmail;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;
  final VoidCallback onShowDeleteModal;
  final ProfileCubit? profileCubit;
  final bool isScrollable;

  const ProfileTabBody({
    super.key,
    required this.displayName,
    required this.displayEmail,
    required this.onLogout,
    required this.onDeleteAccount,
    required this.onShowDeleteModal,
    this.profileCubit,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeroCard(displayName: displayName, displayEmail: displayEmail),
          SizedBox(height: 10.h),
          SectionCard(
            isEmail: profileCubit!.loginMethod == "email",
            title: 'more_accountSettings'.tr,
            children: [
              SettingsRow(
                icon: Icons.person_outline,
                iconBg: skyBg,
                iconColor: skyColor,
                label: 'more_editName'.tr,
                onTap: () {
                  final cubit = profileCubit ?? ProfileCubit.get(context);
                  final homeCubit = HomeCubit.get(context);
                  RoutesManager.navigatorWithoutNavBar(
                    context,
                    BlocProvider.value(
                      value: cubit,
                      child: EditNameScreen(homeCubit: homeCubit),
                    ),
                  );
                },
              ),
              profileCubit!.loginMethod != "email"
                  ? const SizedBox()
                  : SettingsRow(
                      icon: LucideIcons.keyRound,
                      iconBg: primaryLight,
                      iconColor: mainColor,
                      label: 'more_changePassword'.tr,
                      onTap: () {
                        final cubit = profileCubit ?? ProfileCubit.get(context);
                        RoutesManager.navigatorWithoutNavBar(
                          context,
                          BlocProvider.value(
                            value: cubit,
                            child: const ChangePasswordScreen(),
                          ),
                        );
                      },
                    ),
              profileCubit!.loginMethod != "email"
                  ? const SizedBox()
                  : SettingsRow(
                      icon: Icons.email_outlined,
                      iconBg: skyBg,
                      iconColor: skyColor,
                      label: 'more_changeEmail'.tr,
                      onTap: () {
                        final cubit = profileCubit ?? ProfileCubit.get(context);
                        RoutesManager.navigatorWithoutNavBar(
                          context,
                          BlocProvider.value(
                            value: cubit,
                            child: const ChangeEmailScreen(),
                          ),
                        );
                      },
                    ),
            ],
          ),
          SizedBox(height: 10.h),
          SectionCard(
            title: 'more_dangerZone'.tr,
            children: [
              SettingsRow(
                icon: Icons.logout,
                iconBg: redColor.withOpacity(0.12),
                iconColor: redColor,
                label: 'more_logout'.tr,
                labelColor: redColor,
                onTap: onLogout,
                showChevron: false,
              ),
              SettingsRow(
                icon: Icons.delete_outline,
                iconBg: redColor.withOpacity(0.12),
                iconColor: redColor,
                label: 'more_deleteAccount'.tr,
                labelColor: redColor,
                onTap: onShowDeleteModal,
                showChevron: false,
              ),
            ],
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );

    if (isScrollable) {
      return SingleChildScrollView(child: content);
    }
    return content;
  }
}
