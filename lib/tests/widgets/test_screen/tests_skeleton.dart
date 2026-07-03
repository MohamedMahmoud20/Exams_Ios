import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../app_manager/local_data.dart';
import '../../../common/main_header.dart';
import '../../skeleton/tests_screen_skeleton.dart';

/// Loading skeleton for the tests screen (header + skeleton content).
class TestsSkeleton extends StatelessWidget {
  final Future<void> Function()? onRefresh;

  const TestsSkeleton({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh ?? () async {},
      color: mainColor,
      child: Column(
        children: [
          MainHeader(
            title: 'nav_tests'.tr,
            subtitle: 'home_discoverFuture'.tr,
            icon: LucideIcons.clipboardList,
          ),
          Expanded(
            child: Skeletonizer(
              enabled: true,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 24.h),
                child: const TestsScreenSkeleton(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
