import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

class ProfessionalStandardsCard extends StatelessWidget {
  final String userName;
  final int testsCompleted;
  final int totalTests;
  final double progress;
  final bool discUnlocked;
  final bool hollandUnlocked;
  final bool herrmannUnlocked;
  final bool discCompleted;
  final bool hollandCompleted;
  final bool herrmannCompleted;

  const ProfessionalStandardsCard({
    super.key,
    required this.userName,
    required this.testsCompleted,
    required this.totalTests,
    required this.progress,
    required this.discUnlocked,
    required this.hollandUnlocked,
    required this.herrmannUnlocked,
    this.discCompleted = false,
    this.hollandCompleted = false,
    this.herrmannCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final progressPct = '${(progress.clamp(0.0, 1.0) * 100).toInt()}%';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 15.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientHero,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -50,
            left:  190.w ,
            child: Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(shape: BoxShape.circle, color: white10),
            ),
          ),
          Positioned(
            bottom: -50,
            right: 260.w ,
            child: Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(shape: BoxShape.circle, color: white10.withValues(alpha: 0.05)),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15.r),
                      color: white20,
                    ),
                    child: Center(
                      child: Text(
                        userName.isNotEmpty && userName != '-----'
                            ? userName.substring(0, 1).toUpperCase()
                            : '—',
                        style: WhiteTitle.display5(context).copyWith(fontSize: 22.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 3.h,),
                        Text(
                          'home_professionalStandards'.tr,
                          style: MainLabel.display5(context).copyWith(
                            color: white70,
                            fontWeight: FontWeight.w500,
                            fontSize: 9.sp,
                          ),
                        ),
                        Text(
                          userName,
                          style: WhiteTitle.display5(context).copyWith(fontSize: userNameFontSize(userName)),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$testsCompleted',
                            style: WhiteTitle.display5(context).copyWith(fontSize: 25.sp),
                          ),
                          Text(
                            '/$totalTests',
                            style: WhiteTitle.display5(context).copyWith(fontSize: 17.sp),
                          ),
                        ],
                      ),
                      Text(
                        'home_testsCompleted'.tr,
                        style: GreyLabel.display5(context).copyWith(
                          color: white70,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Text(
                    'home_yourJourney'.tr,
                    style: GreyLabel.display5(context).copyWith(
                      color: white70,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    progressPct,
                    style: WhiteLabel.display5(context).copyWith(fontSize: 11.sp),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 5.h,
                  backgroundColor: white20,
                  valueColor: const AlwaysStoppedAnimation<Color>(whiteColor),
                ),
              ),
              SizedBox(height: 15.h),
              Row(
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Expanded(
                    child: _TestChip(
                      label: 'home_disc'.tr,
                      icon: ExamTypeTheme.iconDisc,
                      unlocked: discUnlocked,
                      completed: discCompleted,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _TestChip(
                      label: 'home_holland'.tr,
                      icon: hollandUnlocked ? ExamTypeTheme.iconHolland : LucideIcons.lock,
                      unlocked: hollandUnlocked,
                      completed: hollandCompleted,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _TestChip(
                      label: 'home_herrmann'.tr,
                      icon: herrmannUnlocked ? ExamTypeTheme.iconHerrmann : LucideIcons.lock,
                      unlocked: herrmannUnlocked,
                      completed: herrmannCompleted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TestChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool unlocked;
  final bool completed;

  const _TestChip({
    required this.label,
    required this.icon,
    required this.unlocked,
    this.completed = false,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 6.w),
          decoration: BoxDecoration(
            color: white15,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14.sp, color: whiteColor),
              SizedBox(height: 3.h),
              Flexible(
                child: Text(
                  label,
                  style: WhiteLabel.display5(context).copyWith(fontSize: 11.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (completed)
          Positioned(
            top: 5,
            left: !isRTL ? null : 8.w,
            right: !isRTL ? 8.w : null,
            child: Container(
              width: 11.w,
              height: 11.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: whiteColor, width: 1.5),
              ),
              child: Icon(LucideIcons.check, size: 7.sp, color: whiteColor),
            ),
          ),
      ],
    );
  }
}
