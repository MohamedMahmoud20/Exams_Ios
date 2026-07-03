import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_manager/local_data.dart';
import '../utilities/app_functions.dart';
import '../utilities/text_style.dart';
import 'clickable_widget.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    final items = [
      _NavItem(icon: LucideIcons.house, label: 'nav_home'.tr),
      _NavItem(icon: LucideIcons.clipboardList, label: 'nav_tests'.tr),
      _NavItem(icon: LucideIcons.chartColumn, label: 'nav_results'.tr),
      _NavItem(icon: LucideIcons.ellipsis, label: 'nav_more'.tr),
    ];

    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = (bottomInset + 10.h).clamp(0.0, double.infinity);
    return Container(
      padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 10.h , bottom:bottomPadding),
      decoration: BoxDecoration(
        color: whiteColor,
        border: Border(top: BorderSide(color: mainColor.withValues(alpha: 0.1), width: 1)),
      ),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = selectedIndex == index;
            final itemColor = isSelected ? mainColor : Colors.grey;
            return Expanded(
              child: ClickableWidget(
                onTap: () => onTap(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 20.sp, color: itemColor),
                    SizedBox(height: 2.h),
                    Text(
                      item.label,
                      style: MainTitle.display5(context).copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: itemColor,
                      ),
                    ),
                  ],
                ),
            ));
          }),
        ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem({required this.icon, required this.label});
}
