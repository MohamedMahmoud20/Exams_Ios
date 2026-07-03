import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';

class HomeScreenSkeleton extends StatelessWidget {
  const HomeScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 10.h),
        Container(
          height: 180.h,
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome', style: TextStyle(fontSize: 14.sp)),
              SizedBox(height: 6.h),
              Text('Tests completed', style: TextStyle(fontSize: 12.sp)),
              SizedBox(height: 12.h),
              Container(height: 8.h, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(4.r))),
              SizedBox(height: 15.h),
              Row(
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                children: List.generate(3, (_) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Container(height: 50.h, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(12.r))),
                  ),
                )),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 90.h,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(width: 45.w, height: 45.w, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(12.r))),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Start exam', style: TextStyle(fontSize: 14.sp)),
                    SizedBox(height: 4.h),
                    Text('Description placeholder', style: TextStyle(fontSize: 11.sp), maxLines: 1),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Align(
          alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          child: Text('Explore Tests', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900)),
        ),
        SizedBox(height: 8.h),
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: List.generate(3, (_) => Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Column(
                children: [
                  Container(height: 55.h, decoration: BoxDecoration(color: skeletonGreyLight, borderRadius: BorderRadius.circular(16.r))),
                  SizedBox(height: 4.h),
                  Container(height: 24.h, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(8.r))),
                ],
              ),
            ),
          )),
        ),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Did you know?', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w900)),
              SizedBox(height: 8.h),
              Text('Placeholder text for did you know section. Second line of content here.', style: TextStyle(fontSize: 12.sp), maxLines: 2),
            ],
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
