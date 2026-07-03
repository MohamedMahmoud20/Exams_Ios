import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../common/clickable_widget.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

class StartExamCard extends StatelessWidget {
  final VoidCallback? onTap;
  final bool allComplete;

  const StartExamCard({super.key, this.onTap, this.allComplete = false});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    if (allComplete) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: primaryLight,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: mainColor.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradientPrimary, begin: Alignment.topLeft, end: Alignment.bottomRight,),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(LucideIcons.trophy, color: whiteColor, size: 18.sp),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'home_allTestsComplete'.tr,
                    style: BlackTitle.display5(context).copyWith(fontSize: 14.sp,fontWeight: FontWeight.w900),
                    textAlign: isRTL ? TextAlign.right : TextAlign.left,
                  ),
                  Text(
                    'home_allTestsCompleteDesc'.tr,
                    style: GreyLabel.display5(context).copyWith(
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
      );
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16.r),
      child: ClickableWidget(
        onTap: onTap ?? () {},
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 8.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: secondary,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                width: 35.w,
                height: 35.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientHero,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(LucideIcons.sparkles, color: whiteColor, size: 16.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'home_startFirstExam'.tr,
                      style:BlackTitle.display5(context).copyWith(fontSize: 12.sp,fontWeight: FontWeight.w600),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                    SizedBox(height: 2.h,),
                    Text(
                      'home_startFirstExamDesc'.tr,
                      style: GreyLabel.display5(context).copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                  ],
                ),
              ),
              Icon(isRTL ?  LucideIcons.arrowLeft : LucideIcons.arrowRight, size: 20.sp, color: mainColor),
            ],
          ),
        ),
      ),
    );
  }
}
