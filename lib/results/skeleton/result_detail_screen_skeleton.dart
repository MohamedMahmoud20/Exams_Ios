import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';

class ResultDetailScreenSkeleton extends StatelessWidget {
  const ResultDetailScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero card placeholder
        Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 22.h,
                width: 80.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(999.r),
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                height: 26.h,
                width: 180.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                height: 14.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                height: 14.h,
                width: 200.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                height: 12.h,
                width: 100.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        // Section card placeholders
        _sectionCard(isRTL: isRTL, bodyLines: 3),
        SizedBox(height: 20.h),
        _sectionCard(isRTL: isRTL, bodyChips: 4),
        SizedBox(height: 20.h),
        _sectionCard(isRTL: isRTL, bodyChips: 3),
        SizedBox(height: 20.h),
        _sectionCard(isRTL: isRTL, bodyChips: 2),
        SizedBox(height: 20.h),
        _sectionCard(isRTL: isRTL, bodyChips: 3),
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _sectionCard({required bool isRTL, int bodyLines = 0, int bodyChips = 0}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: skeletonGreyLight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                height: 12.h,
                width: 90.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
            ],
          ),
          if (bodyLines > 0) ...[
            SizedBox(height: 12.h),
            ...List.generate(bodyLines, (_) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Container(
                height: 14.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            )),
          ],
          if (bodyChips > 0) ...[
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: List.generate(bodyChips, (_) => Container(
                height: 32.h,
                width: 70.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(999.r),
                ),
              )),
            ),
          ],
        ],
      ),
    );
  }
}
