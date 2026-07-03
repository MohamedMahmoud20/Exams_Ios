import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import 'results_widgets.dart';

class ResultSectionHeader extends StatelessWidget {
  final ResultTestMeta meta;
  final String label;
  final int count;
  final bool isRTL;

  const ResultSectionHeader({
    super.key,
    required this.meta,
    required this.label,
    required this.count,
    required this.isRTL,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: meta.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(meta.icon, size: 16.sp, color: whiteColor),
        ),
        SizedBox(width: 10.w),
        Text(label, style: resultTextStyle(14.sp, foreground, w: FontWeight.w500)),
        SizedBox(width: 10.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(color: secondary, borderRadius: BorderRadius.circular(999.r)),
          child: Text('$count', style: resultTextStyle(11.sp, mutedForeground, w: FontWeight.w600)),
        ),
      ],
    );
  }
}
