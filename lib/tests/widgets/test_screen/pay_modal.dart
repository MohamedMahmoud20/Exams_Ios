import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app_manager/local_data.dart';
import '../../../common/toast_helper.dart';
import '../../../utilities/text_style.dart';
import '../../cubit/tests_cubit.dart';
import '../../models/exam_model.dart';
import '../../services/iap_product_resolver.dart';
import '../../../services/iap/iap_purchase_service.dart';
import 'tests_widget.dart';

enum _PayStep { info, purchasing, verifying, success, failed }

/// Shows the IAP purchase bottom sheet.
///
/// Flow: info → native store purchase → success / failed.
void showPayModal({
  required BuildContext context,
  required Exam exam,
  required ExamThemeData theme,
  required bool isRTL,
  required TestsCubit cubit,
  required VoidCallback onSuccessContinue,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    builder:
        (ctx) => _PayModalSheet(
          exam: exam,
          theme: theme,
          isRTL: isRTL,
          cubit: cubit,
          onClose: () => Navigator.of(ctx).pop(),
          onSuccessContinue: () {
            Navigator.of(ctx).pop();
            onSuccessContinue();
          },
        ),
  );
}

class _PayModalSheet extends StatefulWidget {
  final Exam exam;
  final ExamThemeData theme;
  final bool isRTL;
  final TestsCubit cubit;
  final VoidCallback onClose;
  final VoidCallback onSuccessContinue;

  const _PayModalSheet({
    required this.exam,
    required this.theme,
    required this.isRTL,
    required this.cubit,
    required this.onClose,
    required this.onSuccessContinue,
  });

  @override
  State<_PayModalSheet> createState() => _PayModalSheetState();
}

class _PayModalSheetState extends State<_PayModalSheet> {
  _PayStep _payStep = _PayStep.info;
  bool _payLoading = false;
  late final bool _iapSupported = examSupportsIap(widget.exam);

  String get _priceLabel {
    return widget.cubit.priceLabelForExam(widget.exam);
  }

  Future<void> _runPaymentFlow() async {
    final examId = widget.exam.id;
    if (examId.isEmpty) {
      showToast('tests_paymentError'.tr, isError: true);
      return;
    }

    setState(() {
      _payLoading = true;
      _payStep = _PayStep.purchasing;
    });

    try {
      final purchase = await widget.cubit.purchaseFromStore(widget.exam);
      if (!mounted) return;

      setState(() => _payStep = _PayStep.verifying);

      final success = await widget.cubit.verifyAndUnlockExam(
        widget.exam,
        purchase,
      );
      if (!mounted) return;

      if (success) {
        setState(() {
          _payLoading = false;
          _payStep = _PayStep.success;
        });
      } else {
        setState(() {
          _payLoading = false;
          _payStep = _PayStep.failed;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final String technicalError = e.toString();
      debugPrint(technicalError);
      showToast(
        technicalError,
        isError: true,
        duration: const Duration(seconds: 5),
      );

      setState(() {
        _payLoading = false;
        _payStep = _PayStep.failed;
      });
    }
  }

  Future<void> _handlePayNow() async {
    setState(() => _payStep = _PayStep.info);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await _runPaymentFlow();
  }

  Future<void> _handleRetryPayment() async {
    setState(() {
      _payLoading = false;
      _payStep = _PayStep.info;
    });
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    await _runPaymentFlow();
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.isRTL;
    final exam = widget.exam;
    final theme = widget.theme;
    final testName = isRTL ? exam.name.ar : exam.name.en;

    return Container(
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: blackColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 40.w,
                height: 3.h,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      textDirection:
                          isRTL ? TextDirection.rtl : TextDirection.ltr,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: theme.gradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            theme.icon,
                            size: 20.sp,
                            color: whiteColor,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'tests_paymentModalTitle'.tr,
                                style: BlackTitle.display5(context).copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign:
                                    isRTL ? TextAlign.right : TextAlign.left,
                              ),
                              Text(
                                testName,
                                style: GreyTitle.display5(
                                  context,
                                ).copyWith(fontSize: 12.sp),
                                textAlign:
                                    isRTL ? TextAlign.right : TextAlign.left,
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: transparentColor,
                          child: InkWell(
                            onTap: widget.onClose,
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              width: 30.w,
                              height: 30.w,
                              decoration: const BoxDecoration(
                                color: secondary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                size: 18.sp,
                                color: greyTextColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_payStep != _PayStep.success) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'tests_paymentModalDesc'.tr,
                        style: GreyLabel.display5(
                          context,
                        ).copyWith(fontSize: 12.sp, height: 1.4),
                        textAlign: isRTL ? TextAlign.right : TextAlign.left,
                      ),
                    ],

                    SizedBox(height: 15.h),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 15.h,
                      ),
                      decoration: BoxDecoration(
                        color: amberBg,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'tests_price'.tr.toUpperCase(),
                            style: spaceStyle(
                              11.sp,
                              amber,
                              w: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            _priceLabel,
                            style: BlackTitle.display5(context).copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            'tests_priceNote'.tr,
                            style: GreyLabel.display5(
                              context,
                            ).copyWith(fontSize: 10.sp),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 15.h),

                    if (!_iapSupported) ...[
                      _buildNoteBanner(
                        icon: LucideIcons.circleAlert,
                        iconColor: amber,
                        bgColor: amberBg,
                        text: 'tests_iapUnavailable'.tr,
                        textColor: amber,
                        isRTL: isRTL,
                      ),
                      SizedBox(height: 12.h),
                    ],

                    if (_payStep == _PayStep.success) ...[
                      _buildNoteBanner(
                        icon: LucideIcons.circleCheck,
                        iconColor: mainColor,
                        bgColor: primaryLight,
                        text: 'tests_paymentSuccess'.tr,
                        textColor: mainColor,
                        isRTL: isRTL,
                      ),
                      SizedBox(height: 12.h),
                      _buildGradientButton(
                        theme: theme,
                        isRTL: isRTL,
                        label: 'tests_startTest'.tr,
                        onTap: widget.onSuccessContinue,
                      ),
                    ],

                    if (_payStep == _PayStep.failed) ...[
                      _buildNoteBanner(
                        icon: LucideIcons.circleAlert,
                        iconColor: redColor,
                        bgColor: redColor.withValues(alpha: 0.08),
                        text: 'tests_paymentFailed'.tr,
                        textColor: redColor,
                        isRTL: isRTL,
                      ),
                      SizedBox(height: 12.h),
                      _buildGradientButton(
                        theme: theme,
                        isRTL: isRTL,
                        label: 'tests_retryPayment'.tr,
                        icon: LucideIcons.refreshCw,
                        onTap: _payLoading ? null : _handleRetryPayment,
                      ),
                    ],

                    if (_payStep == _PayStep.info && _iapSupported)
                      _buildGradientButton(
                        theme: theme,
                        isRTL: isRTL,
                        label: 'tests_payNow'.tr,
                        icon: LucideIcons.shoppingBag,
                        isLoading: _payLoading,
                        onTap: _payLoading ? null : _handlePayNow,
                      ),

                    if (_payStep == _PayStep.purchasing)
                      _buildProgressStep(
                        label: 'tests_paymentPending'.tr,
                        isRTL: isRTL,
                      ),

                    if (_payStep == _PayStep.verifying)
                      _buildProgressStep(
                        label: 'tests_paymentVerifying'.tr,
                        isRTL: isRTL,
                      ),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressStep({
    required String label,
    required bool isRTL,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          SizedBox(
            width: 18.sp,
            height: 18.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: mainColor,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: spaceStyle(
              13.sp,
              greyTextColor,
              w: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteBanner({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String text,
    required Color textColor,
    required bool isRTL,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Icon(icon, size: 18.sp, color: iconColor),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: spaceStyle(
                12.sp,
                textColor,
                w: FontWeight.w500,
                height: 1.4,
              ),
              textAlign: isRTL ? TextAlign.right : TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientButton({
    required ExamThemeData theme,
    required bool isRTL,
    required String label,
    IconData? icon,
    bool isLoading = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: transparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          height: 40.h,

          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: theme.gradient,
              begin: isRTL ? Alignment.centerRight : Alignment.centerLeft,
              end: isRTL ? Alignment.centerLeft : Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            children:
                isLoading
                    ? [
                      SizedBox(
                        width: 20.sp,
                        height: 20.sp,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: whiteColor,
                        ),
                      ),
                    ]
                    : [
                      if (icon != null) ...[
                        Icon(icon, size: 18.sp, color: whiteColor),
                        SizedBox(width: 10.w),
                      ],
                      Text(
                        label,
                        style: WhiteTitle.display5(context).copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
          ),
        ),
      ),
    );
  }
}
