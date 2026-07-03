import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

class DidYouKnowSection extends StatelessWidget {
  const DidYouKnowSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Icon(LucideIcons.sparkles, size: 12.sp, color: mainColor),
              SizedBox(width: 5.w),
              Text(
                'home_didYouKnow'.tr,
                style: MainTitle.display5(context).copyWith(fontSize: 9.sp),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Text(
            'home_didYouKnowText'.tr,
            style: BlackLabel.display5(context).copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
          ),
        ],
      ),
    );
  }
}
