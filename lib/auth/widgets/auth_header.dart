import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_functions.dart';
import '../../common/svg_image_widget.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String? backRoute;
  final VoidCallback? onBack;
  final IconData? leadingIcon;

  const AuthHeader({
    super.key,
    required this.title,
    this.backRoute,
    this.onBack,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final showBack = backRoute != null || onBack != null;

    return Container(
        width: double.infinity,
        height: 100.h,
        alignment: Alignment.center,
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
        decoration: BoxDecoration(
          gradient: title== "more_changePassword".tr ? LinearGradient(
            colors: [mainColor , mainColor],
            begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
            end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
          ):  LinearGradient(
            colors: gradientHero,
            begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
            end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28.r),
            bottomRight: Radius.circular(28.r),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 15.h,
              left: isRTL ? null : 220.w,
              right: isRTL ? 220.w : null,
              child: Container(
                width: 55.w,
                height: 55.w,
                decoration: BoxDecoration(shape: BoxShape.circle, color: white10),
              ),
            ),
            Row(
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  margin: EdgeInsets.symmetric(vertical: 20.h),
                  padding: leadingIcon == Icons.person_outline ? EdgeInsets.all(9.w) : EdgeInsets.all(0.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: white20,
                    border: Border.all(color: white20, width: 1),
                  ),
                  child: leadingIcon == Icons.person_outline
                      ? svgPictureWidget(iconName: "user", iconSize: 15)
                      : Icon(leadingIcon ?? Icons.explore_outlined, color: whiteColor, size: 19.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title,
                    style: spaceStyle(16.sp, whiteColor, w: FontWeight.w700, height: 22 / 18),
                    textAlign: isRTL ? TextAlign.right : TextAlign.left,
                  ),
                ),
                if (showBack)
                  GestureDetector(
                    onTap: () {
                      if (onBack != null) {
                        onBack!();
                      } else if (backRoute != null) {
                        RoutesManager.pop(context);
                      }
                    },
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: white20,
                        border: Border.all(color: white20, width: 1),
                      ),
                      child: Icon(
                         Icons.chevron_right,
                        color: whiteColor,
                        size: 20.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        )
    );
  }
}
