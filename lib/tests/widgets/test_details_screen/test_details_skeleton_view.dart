import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../app_manager/local_data.dart';
import '../../skeleton/test_details_screen_skeleton.dart';

class TestDetailsSkeletonView extends StatelessWidget {
  const TestDetailsSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Skeletonizer(
          enabled: true,
          child: const TestDetailsScreenSkeleton(),
        ),
    );
  }
}
