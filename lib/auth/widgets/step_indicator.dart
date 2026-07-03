import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../utilities/app_functions.dart';

class StepIndicator extends StatelessWidget {
  final List<String> steps;
  final int current;

  const StepIndicator({
    super.key,
    required this.steps,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 15.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          for (var idx = 0; idx < steps.length; idx++) ...[
            _StepCircle(
              stepNum: idx + 1,
              isDone: current > idx + 1,
              isActive: current == idx + 1,
              label: steps[idx],
              isRTL: isRTL,
            ),
            if (idx < steps.length - 1)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 2,
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: current > idx + 1 ? mainColor : borderColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    SizedBox(height: 15.h,)
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int stepNum;
  final bool isDone;
  final bool isActive;
  final String label;
  final bool isRTL;

  const _StepCircle({
    required this.stepNum,
    required this.isDone,
    required this.isActive,
    required this.label,
    required this.isRTL,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            color: isDone || isActive ? mainColor : secondary,
            shape: BoxShape.circle,
          ),
          child: isDone
              ? Container(
            margin: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              border: Border.all(color: whiteColor, width: 1),
              shape: BoxShape.circle,

            ),
              child: Icon(Icons.check, size: 11.sp, color: whiteColor))
              : Center(
                  child: Text(
                    '$stepNum',
                    style: spaceStyle(11.sp, isActive ? whiteColor : mutedForeground, w: FontWeight.w700),
                  ),
                ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: spaceStyle(9.sp, isActive || isDone ? mainColor : mutedForeground, w: FontWeight.w500),
          textAlign: isRTL ? TextAlign.right : TextAlign.left,
        ),
      ],
    );
  }
}
