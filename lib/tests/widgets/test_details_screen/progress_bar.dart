import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utilities/app_colors.dart';

class ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final Color color;

  const ProgressBar({super.key, required this.current, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? current / total : 0.0;
    return Container(
      color: whiteColor,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0.h),
      child: Column(
        children: [
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: borderColor,
                    valueColor:  AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                '$current/$total',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'Cairo',
                  color: greyTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
