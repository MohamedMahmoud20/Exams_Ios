import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app_manager/local_data.dart';

class OptionCard extends StatelessWidget {
  final String label;
  final String text;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const OptionCard({
    super.key,
    required this.label,
    required this.text,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? accentColor.withOpacity(0.06) : whiteColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: selected ? accentColor : borderColor, width: selected ? 1.5 : 1),
          boxShadow: [
            BoxShadow(color: blackColor.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 1)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                color: selected ? accentColor : secondary,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: selected ? accentColor : borderColor.withOpacity(0.4), width: 1),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                    color: selected ? whiteColor : greyTextColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: selected ? blackColor : darkLabelColor,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
