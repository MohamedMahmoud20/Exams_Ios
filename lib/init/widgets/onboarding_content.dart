import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import 'onboarding_slide_data.dart';

class OnboardingContent extends StatelessWidget {
  final int currentIndex;
  final double slideOpacity;
  final double slideTranslateY;
  final List<double> dotWidths;
  final VoidCallback onNext;
  final bool isLast;

  const OnboardingContent({
    super.key,
    required this.currentIndex,
    required this.slideOpacity,
    required this.slideTranslateY,
    required this.dotWidths,
    required this.onNext,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    bool isArabic = localeIsRTL();
    final slide = onboardingSlides[currentIndex];
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Expanded(
      flex: 80,
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xxxl.w,
          right: AppSpacing.xxxl.w,
          top: (AppSpacing.xxl -5.h).h,
          bottom: bottomPadding + 16.h,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Progress dots (active = elongated green, inactive = grey)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              children: List.generate(3, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: dotWidths[i].w,
                  height: 7.h,
                  margin: EdgeInsets.symmetric(
                    horizontal: (AppSpacing.sm - 2) / 2,
                  ),
                  decoration: BoxDecoration(
                    color: primaryHexColor.withValues(
                      alpha: i == currentIndex ? 1.0 : 0.35,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                );
              }),
            ),
            SizedBox(height: AppSpacing.sm.h),
            // Title + description
            Expanded(
              child: AnimatedOpacity(
                opacity: slideOpacity,
                duration: const Duration(milliseconds: 200),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  transform: Matrix4.translationValues(0, slideTranslateY, 0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment:  CrossAxisAlignment.start,
                      children: [
                        Text(
                          slide.titleKey.tr,
                          textAlign: isArabic ? TextAlign.right : TextAlign.left,
                          style: SlideTitle.display5(context),
                        ),
                        SizedBox(height: (AppSpacing.sm + 2).h),
                        Text(
                          slide.descKey.tr,
                          textAlign:
                              isArabic ? TextAlign.right : TextAlign.left,
                          style: SlideDesc.display5(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // CTA button (Next or Get Started + chevron)
            GestureDetector(
              onTap: onNext,
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.only(top: AppSpacing.lg.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientPrimary,
                    begin: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                    end: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      Text(
                        isLast ? "onboarding_get_started".tr : "onboarding_next".tr,
                        style: CtaButtonText.display5(context),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      Icon(
                        isArabic ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                        size: 16.sp,
                        color: whiteColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
