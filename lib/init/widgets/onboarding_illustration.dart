import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import 'onboarding_slide_data.dart';

class OnboardingIllustration extends StatelessWidget {
  final SlideData slide;
  final int currentIndex;
  final double slideOpacity;
  final VoidCallback onSkip;
  final bool isLast;

  const OnboardingIllustration({
    super.key,
    required this.slide,
    required this.currentIndex,
    required this.slideOpacity,
    required this.onSkip,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    bool isArabic = localeIsRTL();

    return Expanded(
      flex: 90,
      child: Container(
        clipBehavior: Clip.hardEdge,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: slide.gradientColors,
            begin: isArabic ? Alignment.topRight : Alignment.topLeft,
            end: isArabic ? Alignment.bottomLeft : Alignment.bottomRight,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Blob top
            Positioned(
              top: -40,
              right: isArabic ? null : -40,
              left: isArabic ? -40 : null,
              child: Container(width: 200.w, height: 200.w, decoration: const BoxDecoration(shape: BoxShape.circle, color: white10,),),
            ),
            // Blob bottom
            Positioned(
              bottom: -24,
              left: isArabic ? null : -24,
              right: isArabic ? -24 : null,
              child: Container(width: 160.w, height: 160.w, decoration: BoxDecoration(shape: BoxShape.circle, color: whiteColor.withValues(alpha: 0.08),),),
            ),
            // Skip button (hidden on last slide)
            if (!isLast)
              Positioned(
                top: 20.h,
                right: isArabic ? null : 20.w,
                left: isArabic ? 20.w : null,
                child: GestureDetector(
                  onTap: onSkip,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: white20,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: whiteColor.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      "onboarding_skip".tr,
                      style: OnboardingSkipText.display5(context).copyWith(
                        color: whiteColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
              ),
            // Icon with triple rings
            AnimatedOpacity(
              opacity: slideOpacity,
              duration: const Duration(milliseconds: 200),
              child: _buildIconRings(context, slide.icon),
            ),
            Positioned(
              bottom: 24.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h,),
                decoration: BoxDecoration(
                  color: white20,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: whiteColor.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: Text(
                  "${currentIndex + 1} / 3",
                  style: OnboardingBadgeText.display5(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconRings(BuildContext context, IconData icon) {
    return Container(
      width: 208.w,
      height: 208.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: whiteColor.withValues(alpha: 0.08),
        border: Border.all(
          color: whiteColor.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Center(
        child: Container(
          width: 144.w,
          height: 144.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: white10,
            border: Border.all(color: white20, width: 1),
          ),
          child: Center(
            child: Container(
              width: 96.w,
              height: 96.w,
              decoration: BoxDecoration(
                color: whiteColor.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: white30, width: 1),
              ),
              child: Center(
                child: Icon(icon, size: 44.sp, color: whiteColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
