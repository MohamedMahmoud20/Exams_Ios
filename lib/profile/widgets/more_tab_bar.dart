import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../common/clickable_widget.dart';
import '../../common/svg_image_widget.dart';
import '../../utilities/text_style.dart';

class MoreTabBar extends StatelessWidget {
  final String selectedTab;
  final ValueChanged<String> onTabSelected;

  const MoreTabBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final tabs = [
      _TabItem(id: 'profile', label: 'more_profile'.tr, icon: Icons.person_outline),
      _TabItem(id: 'language', label: 'common_language'.tr, icon: Icons.language_outlined),
      _TabItem(id: 'terms', label: 'more_terms'.tr, icon: Icons.description_outlined),
      _TabItem(id: 'privacy', label: 'more_privacy'.tr, icon: Icons.security_outlined),
    ];

    return SizedBox(
      height: 55.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        itemCount: tabs.length,
        separatorBuilder: (context, index) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final t = tabs[index];
          final isSelected = selectedTab == t.id;

          return Material(
            color: isSelected ? mainColor : greyTextColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20.r),
            child: ClickableWidget(
              onTap: () => onTabSelected(t.id),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 12.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                  children: [
                    t.icon == Icons.person_outline ? svgPictureWidget(iconName: "user", iconSize: 22.sp, color: isSelected ? whiteColor : greyTextColor,) : Icon(
                      t.icon,
                      size: 16.sp,
                      color: isSelected ? whiteColor : greyTextColor,
                    ),
                    SizedBox(width: 5.w),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: t.id == "language" && isRTL == true ? 3.h: 0),
                        Text(t.label, style: (isSelected ? WhiteLabel.display5(context) : GreyTitle.display5(context)).copyWith(fontSize: 12.sp, fontWeight: FontWeight.w600,color: isSelected ? whiteColor : greyTextColor,),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TabItem {
  final String id;
  final String label;
  final IconData icon;
  _TabItem({required this.id, required this.label, required this.icon});
}
