import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../utilities/app_functions.dart';

class AuthLayoutHeader extends StatelessWidget {
  const AuthLayoutHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(0, 45.h, 0, 25.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientHero,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28.r),
          bottomRight: Radius.circular(28.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -5,
                left: isRTL ? null : 280.w,
                right: isRTL ? 280.w : null,
                child: Container(width: 55.w, height: 55.w, decoration: BoxDecoration(shape: BoxShape.circle, color: white10,),),
              ),
              Container(
                width: 40.w,
                height: 40.w,
                margin: EdgeInsets.only(left:isRTL ?  0:12.w , right: isRTL ? 12.w:0),
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: white20,
                  border: Border.all(color: white20, width: 1),
                ),
                child: Image.asset("assets/images/splashes_logo.png",),
              ),
            ],
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'app_name'.tr,
                  style: spaceStyle(15.sp, whiteColor, w: FontWeight.w700, height: 22 / 18),
                ),
                SizedBox(height: 2.h),
                Text(
                  'app_tagline'.tr,
                  style: spaceStyle(11.sp, white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
