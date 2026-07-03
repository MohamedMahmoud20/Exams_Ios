import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../app_manager/local_data.dart';

class QuestionCard extends StatelessWidget {
  final int questionNumber;
  final String questionText;
  final List<Color> gradient;

  const QuestionCard({
    super.key,
    required this.questionNumber,
    required this.questionText,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '${'tests_question'.tr} $questionNumber',
              style: TextStyle(
                fontSize: 10.sp,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w600,
                color: whiteColor,
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            questionText,
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
              color: whiteColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
