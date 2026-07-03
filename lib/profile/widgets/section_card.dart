import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

class SectionCard extends StatelessWidget {
  final String title;
  final bool? isEmail;
  final List<Widget> children;

  const SectionCard({super.key, required this.title, required this.children, this.isEmail});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0.h),
            child: Text(
              title.toUpperCase(),
              style: GreyLabel.display5(context).copyWith(
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
                color: mutedForeground,
              ),
              textAlign: isRTL ? TextAlign.right : TextAlign.left,
            ),
          ),
          ...children.asMap().entries.map((e) {
            final isLast = e.key == children.length - 1;
            return Column(
              children: [
                e.value,
                if (!isLast)
                  Divider(height: 1, color:  isEmail ==true ? borderColor : transparentColor),
              ],
            );
          }),
        ],
      ),
    );
  }
}
