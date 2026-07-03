import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app_manager/local_data.dart';

/// Error state for the tests screen (centered message).
class TestsError extends StatelessWidget {
  final String message;
  final Future<void> Function()? onRefresh;

  const TestsError({super.key, required this.message, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh ?? () async {},
      color: mainColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: 0.8.sh,
          alignment: Alignment.center,
          padding: EdgeInsets.all(24.w),
          child: Text(
            message,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
