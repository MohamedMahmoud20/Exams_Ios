import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app_manager/local_data.dart';
import '../../../utilities/app_constants.dart';
import '../../../utilities/text_style.dart';
import '../../models/exam_model.dart';

// ─── Theme for exam (icon + gradient), resolved by exam **name** ───────────
class ExamThemeData {
  final IconData icon;
  final List<Color> gradient;
  final Color accentColor;
  final Color accentBg;
  const ExamThemeData(this.icon, this.gradient, this.accentColor, this.accentBg);
}

ExamThemeData getExamTheme(Exam exam) {
  final name = '${exam.name.en} ${exam.name.ar}'.trim();
  if (nameMatchesHerrmann(name)) return ExamThemeData(ExamTypeTheme.iconHerrmann, gradientWarm, amber, amberBg);
  if (nameMatchesHolland(name)) return ExamThemeData(ExamTypeTheme.iconHolland, gradientHero, skyColor, skyBg);
  if (nameMatchesDisc(name)) return ExamThemeData(ExamTypeTheme.iconDisc, gradientPrimary, mainColor, primaryLight);
  return ExamThemeData(LucideIcons.clipboardList, gradientHero, mainColor, primaryLight);
}

// ─── Detail Hero ──────────────────────────────────────────────────────────
class DetailHero extends StatelessWidget {
  final Exam exam;
  final ExamThemeData theme;
  final bool isDone;
  final bool isLocked;
  final bool isRTL;
  final String title;
  final String description;

  const DetailHero({
    super.key,
    required this.exam,
    required this.theme,
    required this.isDone,
    required this.isLocked,
    required this.isRTL,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 120),
      child: Container(
        key: ValueKey(exam.id),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: theme.gradient,
            begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
            end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -24,
              left: isRTL ? null : -24,
              right: isRTL ? -24 : null,
              child: Container(
                width: 96.w,
                height: 96.w,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: white10),
              ),
            ),
            Positioned(
              bottom: 8,
              left: isRTL ? 16 : null,
              right: isRTL ? null : 16,
              child: Opacity(opacity: 0.15, child: Icon(theme.icon, size: 100.sp, color: whiteColor)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w , vertical: 5.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      if (isDone)
                        Padding(
                          padding:  EdgeInsets.only(top: 8.h),
                          child: TestsBadge.hero(LucideIcons.check, 'home_done'.tr, white25, isRTL),
                        ),
                      if (isLocked) Padding(
                        padding:  EdgeInsets.only(top: 8.h),
                        child: TestsBadge.hero(LucideIcons.lock, 'tests_locked'.tr, amberMuted, isRTL),
                      ),
                    ],
                  ),
                  SizedBox(height: isDone == true || isLocked == true ? 5.h :8.h),
                  Text(title, style: spaceStyle(25.sp, whiteColor, w: FontWeight.w700, height: 0), textAlign: isRTL ? TextAlign.right : TextAlign.left),
                  Text(description, style: spaceStyle(12.sp, white70, height: 1.54), textAlign: isRTL ? TextAlign.right : TextAlign.left),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Badge ─────────────────────────────────────────────────────────────────
class TestsBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color textColor;
  final bool isRTL;
  final EdgeInsets? margin;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double iconSize;
  final FontWeight fontWeight;

  const TestsBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.isRTL,
    this.margin,
    this.padding,
    this.borderRadius = 14,
    this.iconSize = 12,
    this.fontWeight = FontWeight.w600,
  });

  factory TestsBadge.hero(IconData icon, String label, Color color, bool isRTL) => TestsBadge(
        icon: icon,
        label: label,
        bgColor: color,
        textColor: whiteColor,
        isRTL: isRTL,
        // margin: EdgeInsets.only(bottom: 6.h, right: isRTL ? 0 : 6.w, left: isRTL ? 6.w : 0),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        borderRadius: 999,
        iconSize: 11,
        fontWeight: FontWeight.w900,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(borderRadius.r)),
      child: Row(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [

        icon == LucideIcons.check ?   Container(
            padding: EdgeInsets.all(1.r),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99.r),
                border: Border.all(color: textColor, width: 1.w)
            ),
              child: Icon(icon, size: (iconSize - 3).sp, color: textColor)):


        Icon(icon, size: iconSize.sp, color: mainColor),
          SizedBox(width: 3.w),
          Text(label, style: spaceStyle(9.sp, textColor, w: fontWeight , letterSpacing: 1)),
        ],
      ),
    );
  }
}

// ─── Meta Badges Row ───────────────────────────────────────────────────────
class MetaBadgesRow extends StatelessWidget {
  final int questionCount;
  final bool isPaid;
  final bool isLocked;
  final bool isUnlocked;
  final ExamThemeData theme;
  final String priceLabel;
  final bool isRTL;
  final String timeLabel;

  const MetaBadgesRow({
    super.key,
    required this.questionCount,
    required this.isPaid,
    required this.isLocked,
    required this.isUnlocked,
    required this.theme,
    required this.priceLabel,
    required this.isRTL,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      direction: Axis.horizontal,
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      spacing: 5.w,
      runSpacing: 8.h,
      children: [
        TestsBadge(icon: LucideIcons.clipboardList, label: '$questionCount ${'tests_questions'.tr}', bgColor: secondary, textColor: foreground, isRTL: isRTL),
        TestsBadge(icon: LucideIcons.clock, label: timeLabel, bgColor: secondary, textColor: foreground, isRTL: isRTL),
        TestsBadge(icon: LucideIcons.sparkles, label: 'tests_scienceBacked'.tr, bgColor: theme.accentBg, textColor: theme.accentColor, isRTL: isRTL),
        if (!isPaid) TestsBadge(icon: LucideIcons.creditCard, label: 'tests_free'.tr, bgColor: primaryLight, textColor: mainColor, isRTL: isRTL),
        if (isPaid && isLocked) TestsBadge(icon: LucideIcons.creditCard, label: priceLabel, bgColor: amberBg, textColor: amber, isRTL: isRTL),
        if (isPaid && isUnlocked) TestsBadge(icon: LucideIcons.creditCard, label: '$priceLabel · ${'tests_bought'.tr}', bgColor: primaryLight, textColor: mainColor, isRTL: isRTL),
      ],
    );
  }
}

// ─── Measures Card ────────────────────────────────────────────────────────

// ─── CTA Button ───────────────────────────────────────────────────────────
class CtaButton extends StatelessWidget {
  final bool isLocked;
  final ExamThemeData theme;
  final String priceLabel;
  final bool isRTL;
  final VoidCallback onTap;

  const CtaButton({
    super.key,
    required this.isLocked,
    required this.theme,
    required this.priceLabel,
    required this.isRTL,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: theme.gradient,
      begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
      end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(15.r)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: isLocked
              ? [
                  Icon(LucideIcons.lock, size: 15.sp, color: whiteColor),
                  SizedBox(width: 8.w),
                  Text('tests_unlockTest'.tr, style: spaceStyle(15.sp, whiteColor, w: FontWeight.w700)),
                  SizedBox(width: isRTL ? 0 : 4.w),
                  Container(
                    margin: EdgeInsets.only(left: isRTL ? 0 : 4.w, right: isRTL ? 4.w : 0),
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(color: white25, borderRadius: BorderRadius.circular(99.r)),
                    child: Text(priceLabel, style: spaceStyle(12.sp, whiteColor, w: FontWeight.w700)),
                  ),
                ]
              : [
                  Text('tests_startTest'.tr, style: spaceStyle(14.sp, whiteColor, w: FontWeight.w700)),
                  SizedBox(width: 8.w),
                  Icon(isRTL ? LucideIcons.arrowLeft : LucideIcons.arrowRight, size: 18.sp, color: whiteColor),
                ],
        ),
      ),
    );
  }
}
