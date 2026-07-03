import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app_manager/local_data.dart';

class BottomNav extends StatelessWidget {
  final bool isFirst;
  final bool isLast;
  final bool canNext;
  final Color accentColor;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final VoidCallback onEnd;
  final String nextLabel;

  const BottomNav({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.canNext,
    required this.accentColor,
    required this.onBack,
    required this.onNext,
    required this.onEnd,
    required this.nextLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 10.h,
        bottom: MediaQuery.of(context).padding.bottom + 12.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onBack,
                child: Text(
                  'tests_back'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: 'Cairo',
                    color: isFirst ? greyTextColor.withOpacity(0.4) : greyTextColor,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onEnd,
                child: Text(
                  'tests_endExam'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: 'Cairo',
                    color: redColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          GestureDetector(
            onTap: onNext,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 40.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: canNext ? accentColor : secondary,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(
                child: Text(
                  nextLabel,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    color: canNext ? whiteColor : greyTextColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
