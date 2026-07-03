import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/text_style.dart';
import '../models/my_result_list_item.dart';
import 'result_selector_header.dart';
import 'results_widgets.dart';
import '../screens/result_detail_screen.dart';

String _sectionLabel(String type) {
  if (type == testNameDisc) return 'tests_disc'.tr;
  if (type == testNameHolland) return 'tests_holland'.tr;
  return 'tests_herrmann'.tr;
}

/// List of results grouped by test type with section headers.
class ResultsList extends StatelessWidget {
  final List<MyResultListItem> resultsList;
  final bool isRTL;
  final String lang;

  const ResultsList({
    super.key,
    required this.resultsList,
    required this.isRTL,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = resultsList.toList()..sort((a, b) => b.date.compareTo(a.date));
    final grouped = {
      testNameDisc: sorted.where((r) => r.testType == testNameDisc).toList(),
      testNameHolland: sorted.where((r) => r.testType == testNameHolland).toList(),
      testNameHerrmann: sorted.where((r) => r.testType == testNameHerrmann).toList(),
    };

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
      itemCount: resultTestOrder.length,
      itemBuilder: (context, i) {
        final type = resultTestOrder[i];
        final group = grouped[type] ?? [];
        if (group.isEmpty) return const SizedBox.shrink();

        final meta = getResultTestMeta(type);
        return Padding(
          padding: EdgeInsets.only(bottom: 5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: ResultSectionHeader(
                  meta: meta,
                  label: _sectionLabel(type),
                  count: group.length,
                  isRTL: isRTL,
                ),
              ),
              ...group.asMap().entries.map((e) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: ResultCard(
                      result: e.value,
                      index: e.key,
                      meta: meta,
                      typeLabel: e.value.title(lang),
                      isRTL: isRTL,
                      onTap: () => RoutesManager.navigatorWithoutNavBar(
                          context, ResultDetailScreen(resultId: e.value.id)),
                    ),
                  )),
              SizedBox(height: 5.h),
            ],
          ),
        );
      },
    );
  }
}

/// Empty state when user has no results yet.
class EmptyState extends StatelessWidget {
  final bool isRTL;

  const EmptyState({super.key, required this.isRTL});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: secondary,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Icon(LucideIcons.clipboardList, size: 32.sp, color: mutedForeground),
          ),
          SizedBox(height: 16.h),
          Text(
            'result_noResultsYet'.tr,
            style: resultTextStyle(16.sp, foreground, w: FontWeight.w600),
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
          ),
          SizedBox(height: 4.h),
          Text(
            'result_noResults'.tr,
            style: resultTextStyle(13.sp, mutedForeground),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Single result row card (tap to open detail).
class ResultCard extends StatelessWidget {
  final MyResultListItem result;
  final int index;
  final ResultTestMeta meta;
  final String typeLabel;
  final bool isRTL;
  final VoidCallback onTap;

  const ResultCard({
    super.key,
    required this.result,
    required this.index,
    required this.meta,
    required this.typeLabel,
    required this.isRTL,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = index == 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                gradient: isFirst
                    ? LinearGradient(
                        colors: meta.gradient,
                        begin: isRTL ? Alignment.topRight : Alignment.topLeft,
                        end: isRTL ? Alignment.bottomLeft : Alignment.bottomRight,
                      )
                    : null,
                color: secondary,
                borderRadius: BorderRadius.circular(14.r),
              ),
              alignment: Alignment.center,
              child: Text('${index + 1}', style: resultTextStyle(12.sp, isFirst ? whiteColor : mutedForeground, w: FontWeight.w500),),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      Flexible(
                        child: Text(
                          typeLabel,
                          style: resultTextStyle(11.sp, foreground,
                              w: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isFirst) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: primaryLight,
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            'result_latest'.tr,
                            style: resultTextStyle(10.sp, mainColor, w: FontWeight.w500),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    formatResultDate(result.date, isRTL ? 'ar' : 'en'),
                    style: resultTextStyle(10.sp, mutedForeground),
                  ),
                ],
              ),
            ),
            Icon(
              isRTL ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 16.sp,
              color: mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
