
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app_manager/local_data.dart';
import '../../../utilities/text_style.dart';
import '../../models/exam_model.dart';
import 'tests_widget.dart';

class MeasuresCard extends StatelessWidget {
  final Exam exam;
  final ExamThemeData theme;
  final bool isRTL;
  final String questionLabel;
  final String answerText;

  const MeasuresCard({
    super.key,
    required this.exam,
    required this.theme,
    required this.isRTL,
    required this.questionLabel,
    required this.answerText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20.r), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: theme.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(theme.icon, size: 13.sp, color: whiteColor),
              ),
              SizedBox(width: 8.w),
              Text(questionLabel.toUpperCase(), style: spaceStyle(9.5.sp, mutedForeground, w: FontWeight.w700), textAlign: isRTL ? TextAlign.right : TextAlign.left),
            ],
          ),
          SizedBox(height: 6.h),
          Text(answerText, style: spaceStyle(10.sp, mutedForeground, height: 1.3), textAlign: isRTL ? TextAlign.right : TextAlign.left),
        ],
      ),
    );
  }
}
