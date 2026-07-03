/// Mirrors the selector tab button in tests.tsx (selectorBtn)
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app_manager/local_data.dart';
import '../../../utilities/text_style.dart';


class TestSelectorTab extends StatelessWidget {
  final String type;
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final bool isActive;
  final bool isDone;
  final bool isLocked;
  final bool isPaid;
  final bool isUnlocked;
  final String priceLabel;
  final String boughtLabel;
  final String freeLabel;
  final VoidCallback onTap;

  const TestSelectorTab({
    super.key,
    required this.type,
    required this.label,
    required this.icon,
    required this.gradient,
    required this.isActive,
    required this.isDone,
    required this.isLocked,
    required this.isPaid,
    required this.isUnlocked,
    required this.priceLabel,
    required this.boughtLabel,
    required this.freeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isActive ? primaryLight : secondary,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isActive ? mainColor : borderColor,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with badge
            SizedBox(
              width: 40.w,
              height: 40.w,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(icon, color: whiteColor, size: 18.sp),
                  ),
                  if (isDone && !isLocked)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 18.w,
                        height: 18.w,
                        padding: EdgeInsets.all(3.w),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: whiteColor,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: mainColor,
                              width: 1.2,
                            ),
                          ),
                          child: Icon(LucideIcons.check,
                              size: 8.sp, color: mainColor),
                        ),
                      ),
                    ),
                  if (isLocked)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 18.w,
                        height: 18.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: amber,
                        ),
                        child: Icon(LucideIcons.lock,
                            size: 10.sp, color: whiteColor),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            // Label
            Text(
              label,
              style: spaceStyle(12.sp, isActive ? mainColor : mutedForeground, w: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            // Price pill
            if (isLocked)
              _PricePill(label: priceLabel, bgColor: amberBg, textColor: amber)
            else if (!isPaid)
              _PricePill(label: freeLabel, bgColor: primaryLight, textColor: mainColor)
            else if (isPaid && isUnlocked)
              _BoughtPill(price: priceLabel, bought: boughtLabel),
          ],
        ),
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _PricePill(
      {required this.label,
      required this.bgColor,
      required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99.r),
      ),
      child: Text(
        label,
        style: spaceStyle(9.sp, textColor, w: FontWeight.w700),
      ),
    );
  }
}

class _BoughtPill extends StatelessWidget {
  final String price;
  final String bought;
  const _BoughtPill({required this.price, required this.bought});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: primaryLight,
        borderRadius: BorderRadius.circular(99.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            price,
            style: spaceStyle(8.sp, mutedForeground, w: FontWeight.w700),
          ),
          Text(' · ', style: spaceStyle(8.sp, mutedForeground)),
          Text(
            bought,
            style: spaceStyle(8.sp, mainColor, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
