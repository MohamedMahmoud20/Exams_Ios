import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../auth/screens/login_screen.dart';
import '../../utilities/app_functions.dart';
import '../../common/confirm_action_dialog.dart';
import '../../common/toast_helper.dart';
import '../../app_manager/routes_manager.dart';
import '../cubit/profile_cubit.dart';
import '../state/profile_states.dart';
import '../widgets/language_tab_body.dart';
import '../../common/main_header.dart';
import '../widgets/more_tab_bar.dart';
import '../widgets/profile_tab_body.dart';
import '../widgets/terms_tab_body.dart';
import '../widgets/test_tab_body.dart';
import '../widgets/privacy_tab_body.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit()..loadUser()..loadScenario(),
      child: Directionality(
        textDirection: textDirectionFromLocale(),
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state is ProfileLoggedOutState) {
              showToast('more_loggedOut'.tr);
              RoutesManager.navigatorAndRemoveToRoot(const LoginScreen());
            } else if (state is ProfileDeletedState) {
              showToast('more_accountDeleted'.tr);
              RoutesManager.navigatorAndRemoveToRoot(const LoginScreen());
            } else if (state is ProfileDeleteAccountErrorState) {
              showToast(state.message, isError: true);
            }
          },
          builder: (context, state) {
            final cubit = ProfileCubit.get(context);
            final displayName = cubit.displayName;
            final isArabic = localeIsRTL();

            return Scaffold(
              backgroundColor: background,
              body: RefreshIndicator(
                onRefresh: () => cubit.refresh(),
                color: mainColor,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: MainHeader(
                        title: 'nav_more'.tr,
                        subtitle: displayName,
                        icon: LucideIcons.user,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: MoreTabBar(
                        selectedTab: cubit.currentTab,
                        onTabSelected: (tab) => cubit.setTab(tab),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _buildTabBody(context, cubit, isArabic),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 100.h)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBody(BuildContext context, ProfileCubit cubit, bool isArabic) {
    switch (cubit.currentTab) {
      case 'profile':
        return ProfileTabBody(
          isScrollable: false,
          displayName: cubit.displayName,
          displayEmail: cubit.displayEmail,
          profileCubit: cubit,
          onLogout: () {
            ConfirmActionDialog.show(
              context,
              icon: Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  color: redColor.withOpacity(0.12),
                ),
                child: Icon(Icons.logout_rounded, size: 22.sp, color: redColor),
              ),
              title: 'more_logoutTitle'.tr,
              message: 'more_logoutConfirm'.tr,
              cancelLabel: 'more_cancel'.tr,
              confirmLabel: 'more_logout'.tr,
              confirmColor: redColor,
              onCancel: () => Navigator.of(context, rootNavigator: true).pop(),
              onConfirm: () async {
                Navigator.of(context, rootNavigator: true).pop();
                await cubit.logout();
              },
            );
          },
          onDeleteAccount: () async {},
          onShowDeleteModal: () {
            ConfirmActionDialog.show(
              context,
              icon: Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  color: redColor.withOpacity(0.12),
                ),
                child: Icon(Icons.delete_outline, size: 22.sp, color: redColor),
              ),
              title: 'more_deleteAccountTitle'.tr,
              message: 'more_deleteAccountConfirm'.tr,
              cancelLabel: 'more_cancel'.tr,
              confirmLabel: 'more_delete'.tr,
              confirmColor: redColor,
              onCancel: () => Navigator.of(context, rootNavigator: true).pop(),
              onConfirm: () async {
                Navigator.of(context, rootNavigator: true).pop();
                await cubit.deleteAccount();
              },
            );
          },
        );
      case 'language':
        return LanguageTabBody(
          isScrollable: false,
          isArabic: isArabic,
          onLanguageSelected: (code) async {
            await cubit.setLocale(code);
          },
        );
      case 'terms':
        return const TermsTabBody(isScrollable: false);
      case 'privacy':
        return const PrivacyTabBody(isScrollable: false);
      case 'test':
        return TestTabBody(
          isScrollable: false,
          scenario: cubit.scenario,
          onScenarioSelected: (value) async {
            await cubit.setScenario(value);
            if (context.mounted) {
              final msg = value == 'new' ? 'more_switchedToNew'.tr : 'more_switchedToReturning'.tr;
              final sub = value == 'new' ? 'more_switchedToNewDesc'.tr : '';
              showToast(sub.isEmpty ? msg : '$msg\n$sub');
            }
          },
        );
      default:
        return const SizedBox();
    }
  }
}
