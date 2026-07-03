import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_functions.dart';

/// White section card with optional gradient icon header.
Widget resultSectionCard({
  required bool isRTL,
  required Widget headerRow,
  required Widget body,
}) {
  return Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: borderColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headerRow,
        SizedBox(height: 8.h),
        body,
      ],
    ),
  );
}

/// Meta for result list/detail: icon + gradient by test **name** (disc, holland, herrmann).
class ResultTestMeta {
  final IconData icon;
  final List<Color> gradient;

  const ResultTestMeta(this.icon, this.gradient);
}

ResultTestMeta getResultTestMeta(String testTypeName) {
  return ResultTestMeta(
    ExamTypeTheme.iconFor(testTypeName),
    ExamTypeTheme.gradientFor(testTypeName),
  );
}

/// Section header: gradient icon box + label + count badge.
