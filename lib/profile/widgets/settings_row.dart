import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../common/clickable_widget.dart';
import '../../common/svg_image_widget.dart';
import '../../utilities/text_style.dart';

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final VoidCallback onTap;
  final bool showChevron;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    this.labelColor,
    required this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return ClickableWidget(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              padding: icon == Icons.person_outline  ? EdgeInsets.all(7.w) : EdgeInsets.all(0.w),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: icon == Icons.person_outline ? svgPictureWidget(iconName: "user" ,iconSize: 16.sp , color: iconColor) : Icon(icon, size: 14.sp, color: iconColor),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                label,
                style: (labelColor != null ? BlackTitle.display5(context).copyWith(color: labelColor , fontSize: 11.sp) :
                BlackTitle.display5(context).copyWith(color: labelColor, fontSize: 11.sp , fontWeight: isRTL ? FontWeight.w500 : FontWeight.w600)),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
            ),
            if (showChevron)
              Icon(
                 Icons.chevron_right,
                size: 20.sp,
                color: greyTextColor,
              ),
          ],
        ),
      ),
    );
  }
}
