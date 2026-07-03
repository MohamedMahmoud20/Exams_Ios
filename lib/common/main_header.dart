import 'package:exam_flutter/common/svg_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_manager/local_data.dart';
import '../utilities/app_functions.dart';
import '../utilities/text_style.dart';

class MainHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Color>? gradient;
  final bool showBack;
  final VoidCallback? onBack;

  const MainHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = LucideIcons.compass,
    this.gradient,
    this.showBack = false,
    this.onBack,
  });

  List<Color> get _colors => gradient ?? gradientHero;

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 45.h, 20.w, 15.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _colors,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(25.r),
          bottomLeft: Radius.circular(25.r),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -10,
            left: isRTL ? null :  showBack==false ?  260.w : 225.w,
            right: isRTL ? showBack==false ?  260.w : 225.w : null,
            child: Container(
              width: 55.w,
              height: 55.w,
              decoration: BoxDecoration(shape: BoxShape.circle, color: white10),
            ),
          ),
          Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: white20,
                  border: Border.all(color: white30, width: 0.7),
                ),
                child: icon == LucideIcons.user? Padding(
                  padding:  EdgeInsets.all(1.8.h),
                  child: svgPictureWidget(iconName: "user" ),
                ): Icon(icon, color: whiteColor, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: WhiteTitle.display5(context).copyWith(fontSize: userNameFontSize(title.length >5 ? title.substring(6) : title)),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      Padding(
                        padding:  EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          subtitle!,
                          style: GreyLabel.display5(context).copyWith(
                            color: white70,
                            fontWeight: FontWeight.w400,
                            fontSize: 12.sp,
                          ),
                          textAlign: isRTL ? TextAlign.right : TextAlign.left,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showBack) ...[
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: onBack ?? () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: white20,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: white30, width: 0.7),
                    ),
                    child: Icon(isRTL ? LucideIcons.chevronLeft : LucideIcons.chevronRight, color: whiteColor, size: 20.sp),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
