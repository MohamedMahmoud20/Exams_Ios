import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

class ExploreTestsSection extends StatelessWidget {
  final VoidCallback? onViewAll;
  /// Called when a test card is tapped with the test type name: [testNameDisc], [testNameHolland], or [testNameHerrmann].
  final void Function(String testType)? onCardTap;
  final bool discCompleted;
  final bool hollandCompleted;
  final bool herrmannCompleted;

  const ExploreTestsSection({
    super.key,
    this.onViewAll,
    this.onCardTap,
    this.discCompleted = false,
    this.hollandCompleted = false,
    this.herrmannCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Text(
              'home_exploreTests'.tr,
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
        SizedBox(height: 8.h),
        Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Expanded(
              child: _ExploreCard(
                label: 'home_disc'.tr,
                icon: ExamTypeTheme.iconDisc,
                gradient: ExamTypeTheme.gradientFor(testNameDisc),
                completed: discCompleted,
                onTap: onCardTap != null ? () => onCardTap!(testNameDisc) : null,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ExploreCard(
                label: 'home_holland'.tr,
                icon: ExamTypeTheme.iconHolland,
                gradient: ExamTypeTheme.gradientFor(testNameHolland),
                completed: hollandCompleted,
                onTap: onCardTap != null ? () => onCardTap!(testNameHolland) : null,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ExploreCard(
                label: 'home_herrmann'.tr,
                icon: ExamTypeTheme.iconHerrmann,
                gradient: ExamTypeTheme.gradientFor(testNameHerrmann),
                completed: herrmannCompleted,
                onTap: onCardTap != null ? () => onCardTap!(testNameHerrmann) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExploreCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final bool completed;
  final VoidCallback? onTap;

  const _ExploreCard({
    required this.label,
    required this.icon,
    required this.gradient,
    this.completed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 10.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  topRight: Radius.circular(16.r),
                ),
              ),
              child: Icon(icon, color: whiteColor, size: 25.sp),
            ),
            if (completed)
              Positioned(
                top: 6.h,
                left: !isRTL ? null : 6.w,
                right: !isRTL ? 6.w : null,
                child: Container(
                  width: 18.w,
                  height: 15.w,
                  decoration: BoxDecoration(
                    color: whiteColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: whiteColor, width: 1.5),
                  ),
                  child: Container(
                    margin: EdgeInsets.all(1.3.w),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: mainColor, width: 1),),
                      child: Icon(LucideIcons.check, size: 7.sp, color: mainColor)),
                ),
              ),
          ],
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 5.h),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(16.r),
              bottomRight: Radius.circular(16.r),
            ),
          ),
          child: Text(
            label,
            style: BlackLabel.display5(context).copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child);
  }
}
