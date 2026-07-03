
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import '../models/my_result_detail.dart';
import 'results_widgets.dart';

class HeroCard extends StatelessWidget {
  final MyResultDetail detail;
  final ResultTestMeta meta;
  final String typeLabel;
  final String description;
  final String formattedDate;
  final bool isRTL;

  const HeroCard({super.key,
    required this.detail,
    required this.meta,
    required this.typeLabel,
    required this.description,
    required this.formattedDate,
    required this.isRTL,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: meta.gradient,
          begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
          end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -32,
            left: isRTL ? null : -40,
            right: isRTL ? -40 : null,
            child: Container(width: 64.w, height: 64.w, decoration: const BoxDecoration(shape: BoxShape.circle, color: white10)),
          ),
          Positioned(
            bottom: -12,
            left: isRTL ? -12 : null,
            right: isRTL ? null : -12,
            child: Icon(meta.icon, size: 96.sp, color: whiteColor.withOpacity(0.1)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                decoration: BoxDecoration(color: white25, borderRadius: BorderRadius.circular(999.r)),
                child: Text(detail.examName(isRTL ? 'ar' : 'en'), style: resultTextStyle(10.sp, whiteColor, w: FontWeight.w700)),
              ),
              SizedBox(height: 5.h),
              Text(typeLabel, style: resultTextStyle(17.sp, whiteColor, w: FontWeight.w700, height: 30 / 24), textAlign: isRTL ? TextAlign.right : TextAlign.left),
              SizedBox(height: 5.h),
              Text(description, style: resultTextStyle(12.sp, white70, height: 20 / 13), textAlign: isRTL ? TextAlign.right : TextAlign.left, maxLines: 3, overflow: TextOverflow.ellipsis),
              SizedBox(height: 2.h),
              Text(formattedDate, style: resultTextStyle(10.sp, white50), textAlign: isRTL ? TextAlign.right : TextAlign.left),
            ],
          ),
        ],
      ),
    );
  }
}
