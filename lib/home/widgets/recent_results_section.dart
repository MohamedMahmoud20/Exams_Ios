import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../common/clickable_widget.dart';
import '../../results/screens/result_detail_screen.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import '../models/recent_result.dart';

class RecentResultsSection extends StatelessWidget {
  final List<RecentResult> results;
  final VoidCallback? onViewAll;

  const RecentResultsSection({
    super.key,
    required this.results,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) return const SizedBox.shrink();

    final isRTL = localeIsRTL();
    final isArabic = isRTL;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Text(
              'home_recentResults'.tr,
              style: BlackTitle.display5(context).copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'home_viewAll'.tr,
                style: MainLabel.display5(context).copyWith(fontSize: 10.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: results.map((r) => _ResultRow(result: r, isArabic: isArabic, onTap: r.id.isNotEmpty ? () => RoutesManager.navigatorWithoutNavBar(context, ResultDetailScreen(resultId: r.id)) : (){})).toList(),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  final RecentResult result;
  final bool isArabic;
  final VoidCallback? onTap;

  const _ResultRow({required this.result, required this.isArabic, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final tagTextColor = _resolveTagTextColor(result.tagColor);
    final tagBgColor = _resolveTagBgColor(result.tagColor);
    final displayTestName = result.displayTestName(isArabic);
    final displayTag = result.displayTag(isArabic);
    final cardIcon = _resolveTestIcon(displayTestName);
    final cardGradient = _resolveTestGradient(displayTestName);

    return ClickableWidget(
      onTap: onTap!,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: cardGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(cardIcon, color: whiteColor, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Row(
                      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                      children: [
                        Text(
                          displayTestName,
                          style: BlackTitle.display5(context).copyWith(
                            fontWeight: FontWeight.w400,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: tagBgColor,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            displayTag,
                          style: GreyLabel.display5(context).copyWith(
                            fontSize: 9.sp,
                            color: tagTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    result.date,
                    style: GreyLabel.display5(context).copyWith(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: isRTL ? TextAlign.right : TextAlign.left,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: greyTextColor, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Color _resolveTagBgColor(String tagColor) {
    switch (tagColor) {
      case 'blue':
        return tagBgBlue;
      case 'purple':
        return tagBgPurple;
      default:
        return tagBgGreen;
    }
  }

  Color _resolveTagTextColor(String tagColor) {
    switch (tagColor) {
      case 'blue':
        return const Color(0xFF0369A1);
      case 'purple':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF166534);
    }
  }

  IconData _resolveTestIcon(String testName) => ExamTypeTheme.iconFor(testName);

  List<Color> _resolveTestGradient(String testName) => ExamTypeTheme.gradientFor(testName);
}
