import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app_manager/local_data.dart';
import '../../../utilities/app_functions.dart';
import '../../../utilities/text_style.dart';

class InfoCardWidget extends StatelessWidget {
  final String text;
  final IconData icon;

  const InfoCardWidget({super.key, required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: skyBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: skyColor.withOpacity(0.2)),
      ),
      child: Row(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: skyColor.withOpacity(0.18),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: skyColor, size: 18.sp)),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: BlueTitle.display5(context).copyWith(
                fontWeight: FontWeight.w300,
                fontSize: 11.5.sp,
              ),
              textAlign: isRTL ? TextAlign.right : TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
