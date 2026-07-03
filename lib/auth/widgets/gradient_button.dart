import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../utilities/app_functions.dart';
import '../../common/clickable_widget.dart';

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPress;
  final bool loading;
  final Widget? icon;

  const GradientButton({
    super.key,
    required this.label,
    this.onPress,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      height: 40.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        gradient: LinearGradient(
          colors: gradientPrimary,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
      ),
      child: Material(
        color: transparentColor,
        child: ClickableWidget(
          onTap: loading ? () {} : (onPress ?? () {}),
          child: Center(
            child: loading
                ? SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(
                      color: whiteColor,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      Text(
                        label,
                        style: spaceStyle(14.sp, whiteColor, w: FontWeight.w700),
                      ),
                      if (icon != null) ...[SizedBox(width: 8.w), icon!],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
