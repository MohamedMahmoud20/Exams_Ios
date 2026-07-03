import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';

class TestDetailsScreenSkeleton extends StatelessWidget {
  const TestDetailsScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header placeholder (gradient bar)
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12.h,
            left: 20.w,
            right: 20.w,
            bottom: 16.h,
          ),
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20.r),
              bottomRight: Radius.circular(20.r),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 16.h,
                      width: 120.w,
                      decoration: BoxDecoration(
                        color: skeletonGreyDark,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      height: 12.h,
                      width: 90.w,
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
        // Progress bar
        Container(
          color: background,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: skeletonGreyDark,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    height: 11.h,
                    width: 32.w,
                    decoration: BoxDecoration(
                      color: skeletonGreyLight,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Container(
                height: 4.h,
                decoration: BoxDecoration(
                  color: skeletonGreyLight,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
        ),
        // Question card
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: skeletonGreyLight,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 24.h,
                  width: 100.w,
                  decoration: BoxDecoration(
                    color: skeletonGreyDark,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  height: 18.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: skeletonGreyDark,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 18.h,
                  width: 220.w,
                  decoration: BoxDecoration(
                    color: skeletonGreyDark,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Answer options (5 rows)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: List.generate(5, (_) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: skeletonGreyLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Container(
                        height: 14.h,
                        decoration: BoxDecoration(
                          color: skeletonGreyDark,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ),
        ),
        SizedBox(height: 24.h),
        // Bottom nav placeholder
        Container(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 10.h,
            bottom: MediaQuery.of(context).padding.bottom + 12.h,
          ),
          decoration: BoxDecoration(
            color: background,
            border: Border(top: BorderSide(color: borderColor)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(height: 14.h, width: 40.w, decoration: BoxDecoration(color: skeletonGreyLight, borderRadius: BorderRadius.circular(4.r))),
                  Container(height: 14.h, width: 60.w, decoration: BoxDecoration(color: skeletonGreyLight, borderRadius: BorderRadius.circular(4.r))),
                ],
              ),
              SizedBox(height: 10.h),
              Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: skeletonGreyDark,
                  borderRadius: BorderRadius.circular(14.r),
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
