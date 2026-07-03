import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';

class TestsScreenSkeleton extends StatelessWidget {
  const TestsScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 12.h),
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: List.generate(3, (_) => Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  Container(height: 50.h, decoration: BoxDecoration(color: skeletonGreyLight, borderRadius: BorderRadius.circular(12.r))),
                  SizedBox(height: 6.h),
                  Text('Exam', style: TextStyle(fontSize: 10.sp)),
                ],
              ),
            ),
          )),
        ),
        SizedBox(height: 16.h),
        Container(
          height: 140.h,
          decoration: BoxDecoration(
            color: skeletonGreyLight,
            borderRadius: BorderRadius.circular(20.r),
          ),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Test title placeholder', style: TextStyle(fontSize: 18.sp)),
              SizedBox(height: 6.h),
              Text('Description line one. Second line of description text here.', style: TextStyle(fontSize: 12.sp), maxLines: 2),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(height: 28.h, width: 80.w, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(20.r))),
            SizedBox(width: 8.w),
            Container(height: 28.h, width: 70.w, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(20.r))),
            SizedBox(width: 8.w),
            Container(height: 28.h, width: 60.w, decoration: BoxDecoration(color: skeletonGreyDark, borderRadius: BorderRadius.circular(20.r))),
          ],
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Question label', style: TextStyle(fontSize: 11.sp)),
              SizedBox(height: 8.h),
              Text('Answer text placeholder for measures card content area.', style: TextStyle(fontSize: 12.sp), maxLines: 2),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 48.h,
          decoration: BoxDecoration(
            color: skeletonGreyDark,
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ],
    );
  }
}
