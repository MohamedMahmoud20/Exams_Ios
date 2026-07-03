import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../common/svg_image_widget.dart';
import '../../utilities/text_style.dart';

class ProfileHeroCard extends StatelessWidget {
  final String displayName;
  final String displayEmail;

  const ProfileHeroCard({
    super.key,
    required this.displayName,
    required this.displayEmail,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientHero,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -35,
            left: isRTL ? null : 250.w,
            right: isRTL ? 250.w : null,
            child: Container(width: 100.w, height: 100.w, decoration: BoxDecoration(shape: BoxShape.circle, color: white10,),),
          ),
          Positioned(
            bottom: -35,
            left: !isRTL ? null : 265.w,
            right: !isRTL ? 265.w : null,
            child: Container(width: 75.w, height: 75.w, decoration: BoxDecoration(shape: BoxShape.circle, color: white10,),),
          ),
          Padding(
            padding:  EdgeInsets.all( 15.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 65.w,
                  height: 65.w,
                  padding: EdgeInsets.all(15.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: white20,
                    border: Border.all(color: white30, width: 2),
                  ),
                  child: svgPictureWidget(iconName: "user" ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: WhiteTitle.display5(context).copyWith(fontSize: userNameFontSize(displayName)),
                        textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      ),
                      Text(
                        displayEmail,
                        style: GreyLabel.display5(context).copyWith(
                          color: white70,
                          fontWeight: FontWeight.w500,
                          fontSize: userNameFontSize(displayEmail),
                        ),
                        textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
