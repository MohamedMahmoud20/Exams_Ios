import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../app_manager/local_data.dart';
import '../utilities/text_style.dart';

void showToast(
  String message, {
  String? title,
  bool isError = false,
  Duration duration = const Duration(seconds: 2),
}) {
  Get.snackbar(
    title ?? '',
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: whiteColor,
    colorText: foreground,
    margin: EdgeInsets.fromLTRB(16.w, 5.h, 16.w, 0),
    duration: duration,
    borderRadius: 16.r,
    borderColor: mainColor,
    borderWidth: 1.5,
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0.h),
    titleText: title != null && title.isNotEmpty ? Text(title, style: spaceStyle(14.sp, foreground, w: FontWeight.w600)) : const SizedBox.shrink(),
    messageText: Padding(
      padding:  EdgeInsets.only(bottom: 5.h),
      child: Text( message,
        style: spaceStyle(14.sp, foreground, w: FontWeight.w700),
      ),
    ),
    icon: _ToastIcon(isError: isError),
    shouldIconPulse: false,
  );
}

class _ToastIcon extends StatelessWidget {
  final bool isError;

  const _ToastIcon({required this.isError});

  @override
  Widget build(BuildContext context) {
    final color =  mainColor;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w,vertical: 10.h),
      child: Container(
        width: 35.w,
        height: 35.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isError ? redColor.withValues(alpha: 0.12) : primaryLight,
        ),
        child: Container(
          margin: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isError ? redColor.withValues(alpha: 0.12) : primaryLight,
            border: Border.all(color: color, width: 1.5),
          ),
          child: Icon(
            isError ? Icons.close : Icons.check,
            size: 14.sp,
            color: color,
          ),
        ),
      ),
    );
  }
}
