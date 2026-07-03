import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../common/clickable_widget.dart';
import '../../utilities/app_functions.dart';

class SocialButtons extends StatelessWidget {
  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  const SocialButtons({
    super.key,
    this.onGoogle,
    this.onApple,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Row(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      children: [
        Expanded(
          child: _SocialButton(
            label: 'auth_google'.tr,
            icon: Image.asset(
              'assets/images/Google.png',
              height: 20.h,
              width: 20.w,
            ),
            onTap: onGoogle,
          ),
        ),
        // SizedBox(width: 12.w),
        // Expanded(
        //   child: _SocialButton(
        //     label: 'auth_apple'.tr,
        //     icon: Icon(Icons.apple, size: 20.sp, color: blackColor),
        //     onTap: onApple,
        //   ),
        // ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  const _SocialButton({
    required this.label,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return ClickableWidget(
      onTap: onTap ?? () {},
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 9.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            icon,
            SizedBox(width: 8.w),
            Text(
              label,
              style: spaceStyle(14.sp, foreground, w: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
