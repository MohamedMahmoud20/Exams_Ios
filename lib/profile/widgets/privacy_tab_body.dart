import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import '../cubit/profile_cubit.dart';
import '../state/profile_states.dart';

class PrivacyTabBody extends StatelessWidget {
  final bool isScrollable;

  const PrivacyTabBody({super.key, this.isScrollable = true});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) =>
          current is ProfilePrivacyPolicyLoadingState ||
          current is ProfilePrivacyPolicyLoadedState ||
          current is ProfilePrivacyPolicyErrorState,
      builder: (context, state) {
        final cubit = ProfileCubit.get(context);
        final policy = cubit.privacyPolicy;
        final isArabic = localeIsRTL();
        final lang = isArabic ? 'ar' : 'en';

        if (state is ProfilePrivacyPolicyLoadingState && policy == null) {
          return _buildLoadingState();
        }

        if (state is ProfilePrivacyPolicyErrorState && policy == null) {
          return _buildErrorState(state.message, cubit);
        }

        if (policy == null) {
          return const SizedBox.shrink();
        }

        final title = policy['title']?[lang] ?? '';
        final content = policy['content']?[lang] ?? '';

        final body = Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: resultTextStyle(18.sp, foreground, w: FontWeight.bold),
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
              ),
              SizedBox(height: 15.h),
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: borderColor),
                ),
                child: HtmlWidget(
                  content,
                  textStyle: resultTextStyle(13.sp, foreground, height: 1.6),
                  onTapUrl: (url) async {
                    // Handle URL taps if needed
                    return true;
                  },
                ),
              ),
            ],
          ),
        );

        if (isScrollable) {
          return SingleChildScrollView(child: body);
        }
        return body;
      },
    );
  }

  Widget _buildLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 150.w, height: 25.h, color: Colors.white),
            SizedBox(height: 15.h),
            Container(width: double.infinity, height: 400.h, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message, ProfileCubit cubit) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48.sp, color: redColor),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: resultTextStyle(14.sp, greyTextColor),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => cubit.loadPrivacyPolicy(),
              child: Text('try_again'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
