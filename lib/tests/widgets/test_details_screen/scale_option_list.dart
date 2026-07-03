import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app_manager/local_data.dart';
import '../../../utilities/app_functions.dart';
import '../../../utilities/text_style.dart';

class ScaleOptionList extends StatelessWidget {
  final List<int> scaleValues;
  final int? selectedValue;
  final Color accentColor;
  final ValueChanged<int> onSelect;

  const ScaleOptionList({
    super.key,
    required this.scaleValues,
    required this.selectedValue,
    required this.accentColor,
    required this.onSelect,
  });

  bool get _isYesNoScale =>
      scaleValues.length == 2 && scaleValues.toSet().containsAll({0, 1});

  bool get _isLikertScale =>
      scaleValues.length == 5 && scaleValues.toSet().containsAll({1, 2, 3, 4, 5});

  String _yesNoLetter(int value) => value == 1 ? 'A' : 'B';
  String _yesNoWord(BuildContext context, int value) =>
      value == 1 ? 'tests_yes'.tr : 'tests_no'.tr;

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    if (_isYesNoScale) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _YesNoPillOptionItem(
              letter: _yesNoLetter(1),
              text: _yesNoWord(context, 1),
              selected: selectedValue == 1,
              accentColor: accentColor,
              onTap: () => onSelect(1),
              isRTL: isRTL,
            ),
            SizedBox(height: 12.h),
            _YesNoPillOptionItem(
              letter: _yesNoLetter(0),
              text: _yesNoWord(context, 0),
              selected: selectedValue == 0,
              accentColor: accentColor,
              onTap: () => onSelect(0),
              isRTL: isRTL,
            ),
          ],
        ),
      );
    }

    if (_isLikertScale) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 18.w),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'tests_notApplies'.tr,
                    style: spaceStyle(
                      12.sp,
                      darkLabelColor.withOpacity(0.5),
                      w: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'tests_applies'.tr,
                    style: spaceStyle(
                      12.sp,
                      darkLabelColor.withOpacity(0.5),
                      w: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: scaleValues.map((value) {
                  final selected = selectedValue == value;
                  return _ScaleOptionItem(
                    value: value,
                    selected: selected,
                    accentColor: accentColor,
                    onTap: () => onSelect(value),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    }

    // Fallback for non-boolean / non-5-point scales.
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: primaryLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'tests_notApplies'.tr,
            style: GreyLabel.display5(context).copyWith(
              fontSize: 12.sp,
              color: darkLabelColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: scaleValues.map((value) {
                final selected = selectedValue == value;
                return _ScaleOptionItem(
                  value: value,
                  selected: selected,
                  accentColor: accentColor,
                  onTap: () => onSelect(value),
                );
              }).toList(),
            ),
          ),
          Text(
            'tests_applies'.tr,
            style: GreyLabel.display5(context).copyWith(
              fontSize: 12.sp,
              color: darkLabelColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _YesNoPillOptionItem extends StatelessWidget {
  final String letter;
  final String text;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isRTL;

  const _YesNoPillOptionItem({
    required this.letter,
    required this.text,
    required this.selected,
    required this.accentColor,
    required this.onTap,
    required this.isRTL,
  });

  @override
  Widget build(BuildContext context) {
    final circleBg = selected ? accentColor : secondary;
    final circleTextColor = selected ? whiteColor : greyTextColor;
    final border = selected ? accentColor : borderColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: circleBg,
                  border: Border.all(color: border, width: 1),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: spaceStyle(
                      12.sp,
                      circleTextColor,
                      w: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  text,
                  style: spaceStyle(
                    13.sp,
                    darkLabelColor,
                    w: FontWeight.w600,
                    height: 18 / 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaleOptionItem extends StatelessWidget {
  final int value;
  final String? displayLabel;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _ScaleOptionItem({
    required this.value,
    this.displayLabel,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            displayLabel ?? '$value',
            style: BlackTitle.display5(context).copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: darkLabelColor,
            ),
          ),
          SizedBox(height: 8.h),
          SizedBox(
            width: 24.w,
            height: 24.w,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? accentColor : borderColor,
                  width: 1.2,
                ),
                color: transparentColor,
              ),
              child: Center(
                child: selected
                    ? Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
