import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../common/clickable_widget.dart';
import '../../utilities/text_style.dart';

class LanguageTabBody extends StatelessWidget {
  final bool isArabic;
  final ValueChanged<String> onLanguageSelected;
  final bool isScrollable;

  const LanguageTabBody({
    super.key,
    required this.isArabic,
    required this.onLanguageSelected,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'common_switchLanguage'.tr,
            style: BlackTitle.display5(context).copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
          ),
          SizedBox(height: 16.h),
          _LanguageCard(
            flagEmoji: '🇸🇦',
            label: 'common_arabic'.tr,
            isSelected: isArabic,
            onTap: () => onLanguageSelected('ar'),
          ),
          SizedBox(height: 12.h),
          _LanguageCard(
            flagEmoji: '🇬🇧',
            label: 'common_english'.tr,
            isSelected: !isArabic,
            onTap: () => onLanguageSelected('en'),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );

    if (isScrollable) {
      return SingleChildScrollView(child: content);
    }
    return content;
  }
}

class _LanguageCard extends StatelessWidget {
  final String flagEmoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.flagEmoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Material(
      color: isSelected ? primaryLight : whiteColor,
      borderRadius: BorderRadius.circular(12.r),
      child: ClickableWidget(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? mainColor : borderColor,
              width: 1,
            ),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Text(
                flagEmoji,
                style: TextStyle(fontSize: 24.sp),
              ),
              SizedBox(width: 12.w),
              Text(
                label,
                style: BlackTitle.display5(context).copyWith(
                  fontSize: 15.sp,
                  color: isSelected ? mainColor : blackColor,
                ),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
              const Spacer(),
              if (isSelected)
                Container(
                  width: 25.w,
                  height: 25.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mainColor,
                  ),
                  child: Container(
                    margin: EdgeInsets.all(5.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(width: 1,color: whiteColor)),
                      child: Icon(Icons.check, size: 10.sp, color: whiteColor)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
