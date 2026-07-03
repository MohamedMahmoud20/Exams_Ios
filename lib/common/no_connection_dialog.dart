import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../app_manager/local_data.dart';
import '../utilities/text_style.dart';
import 'main_button.dart';

/// Friendly no-internet dialog: icon, title, message, and primary action.
class NoConnectionDialog extends StatelessWidget {
  const NoConnectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = Get.locale?.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      backgroundColor: background,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: secondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 36.sp,
                color: greyTextColor,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'no_connection'.tr,
              style: BigBlackTitle.display5(context).copyWith(fontSize: 18.sp),
              textAlign: isRTL ? TextAlign.right : TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'no_internet_connection'.tr,
              style: GreyLabel.display5(context).copyWith(
                fontSize: 14.sp,
                height: 1.4,
              ),
              textAlign: isRTL ? TextAlign.right : TextAlign.center,
            ),
            SizedBox(height: 24.h),
            MainButton(
              label: 'try_again'.tr,
              color: mainColor,
              labelColor: whiteColor,
              height: 48.h,
              radius: 14.r,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
