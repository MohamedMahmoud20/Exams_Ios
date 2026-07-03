import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import 'results_widgets.dart';

/// Section card header: gradient/color box + icon + label.
Widget resultCardHeader(
  List<Color> colors,
  IconData icon,
  String label,
  Color iconColor, {
  required bool isRTL,
}) {
  return Row(
    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
    children: [
      Container(
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          gradient: colors.length > 1
              ? LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: colors.length == 1 ? colors[0] : null,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, size: 11.sp, color: iconColor),
      ),
      SizedBox(width: 6.w),
      Text(
        label,
        style: resultTextStyle(9.sp, mutedForeground,
            w: FontWeight.w700, letterSpacing: 0.6),
      ),
    ],
  );
}

/// Small pill chip for strengths/weaknesses/fields/tips.
Widget resultChip(String label, {required bool isRTL}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: primaryLight,
      borderRadius: BorderRadius.circular(999.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      children: [
        Container(
          width: 5.w,
          height: 5.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: mainColor,
          ),
        ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: resultTextStyle(11.sp, mainColor, w: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Wider chip for career suggestions.
Widget resultCareerChip(String label, {required bool isRTL}) {
  return Builder(
    builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width * 0.47 - 24.w,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: secondary,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 5.w,
              height: 5.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: mutedForeground.withOpacity(0.5),
              ),
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                label,
                style: resultTextStyle(11.sp, foreground, w: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Bottom bar CTA to download result PDF.
class DownloadPdfCta extends StatelessWidget {
  final ResultTestMeta meta;
  final bool isRTL;
  final VoidCallback onTap;

  const DownloadPdfCta({
    super.key,
    required this.meta,
    required this.isRTL,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 15.h),
      decoration: BoxDecoration(
        color: background,
        border: Border(top: BorderSide(color: borderColor, width: 0.5)),
      ),
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: meta.gradient,
            begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
            end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Material(
          color: transparentColor,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Icon(LucideIcons.download, size: 14.sp, color: whiteColor),
                  SizedBox(width: 6.w),
                  Text(
                    'result_downloadPdf'.tr,
                    style: resultTextStyle(14.sp, whiteColor, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
