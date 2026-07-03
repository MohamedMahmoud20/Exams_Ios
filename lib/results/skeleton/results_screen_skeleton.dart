import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';

class ResultsScreenSkeleton extends StatelessWidget {
  const ResultsScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 12.h),
        // Section header placeholder
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: skeletonGreyLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            SizedBox(width: 10.w),
            Container(
              height: 16.h,
              width: 100.w,
              decoration: BoxDecoration(
                color: skeletonGreyDark,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            const Spacer(),
            Container(
              height: 22.h,
              width: 32.w,
              decoration: BoxDecoration(
                color: skeletonGreyDark,
                borderRadius: BorderRadius.circular(999.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        // Result card placeholders (matching ResultCard layout)
        ...List.generate(4, (_) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: skeletonGreyLight,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: skeletonGreyDark,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14.h,
                        width: 140.w,
                        decoration: BoxDecoration(
                          color: skeletonGreyDark,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        height: 11.h,
                        width: 80.w,
                        decoration: BoxDecoration(
                          color: skeletonGreyDark,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 16.w,
                  height: 16.w,
                  decoration: BoxDecoration(
                    color: skeletonGreyDark,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ),
        )),
        SizedBox(height: 16.h),
        Divider(height: 2.h, color: skeletonGreyLight),
        SizedBox(height: 12.h),
        // Second section header
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: skeletonGreyLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            SizedBox(width: 10.w),
            Container(
              height: 16.h,
              width: 90.w,
              decoration: BoxDecoration(
                color: skeletonGreyDark,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            const Spacer(),
            Container(
              height: 22.h,
              width: 28.w,
              decoration: BoxDecoration(
                color: skeletonGreyDark,
                borderRadius: BorderRadius.circular(999.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14.h,
                      width: 120.w,
                      decoration: BoxDecoration(
                        color: skeletonGreyDark,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      height: 11.h,
                      width: 70.w,
                      decoration: BoxDecoration(
                        color: skeletonGreyDark,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
