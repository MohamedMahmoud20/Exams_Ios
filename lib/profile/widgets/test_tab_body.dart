import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../common/clickable_widget.dart';
import '../../utilities/text_style.dart';

class TestTabBody extends StatelessWidget {
  final String scenario;
  final ValueChanged<String> onScenarioSelected;
  final bool isScrollable;

  const TestTabBody({
    super.key,
    required this.scenario,
    required this.onScenarioSelected,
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
            'more_switchScenario'.tr,
            style: BlackTitle.display5(context).copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
          ),
          SizedBox(height: 16.h),
          _ScenarioCard(
            id: 'new',
            title: 'more_scenarioNew'.tr,
            desc: 'more_scenarioNewDesc'.tr,
            isSelected: scenario == 'new',
            onTap: () => onScenarioSelected('new'),
          ),
          SizedBox(height: 12.h),
          _ScenarioCard(
            id: 'returning',
            title: 'more_scenarioReturning'.tr,
            desc: 'more_scenarioReturningDesc'.tr,
            isSelected: scenario == 'returning',
            onTap: () => onScenarioSelected('returning'),
          ),
          SizedBox(height: 20.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: secondary,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              'more_scenarioNote'.tr,
              style: GreyLabel.display5(context).copyWith(fontSize: 12.sp, height: 1.35),
              textAlign: isRTL ? TextAlign.right : TextAlign.left,
            ),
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

class _ScenarioCard extends StatelessWidget {
  final String id;
  final String title;
  final String desc;
  final bool isSelected;
  final VoidCallback onTap;

  const _ScenarioCard({
    required this.id,
    required this.title,
    required this.desc,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Material(
      color: whiteColor,
      borderRadius: BorderRadius.circular(12.r),
      child: ClickableWidget(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? mainColor : borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.science_outlined,
                size: 22.sp,
                color: isSelected ? mainColor : greyTextColor,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: BlackTitle.display5(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                      ),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      desc,
                      style: GreyLabel.display5(context).copyWith(fontSize: 12.sp),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
