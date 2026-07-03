import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../app_manager/local_data.dart';
import '../utilities/app_functions.dart';
import '../utilities/text_style.dart';
import 'main_button.dart';

/// Reusable confirmation dialog: icon, title, message, Cancel + destructive action button.
/// Use for Exit Exam, Delete Account, Logout, etc.
class ConfirmActionDialog extends StatelessWidget {
  final Widget icon;
  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const ConfirmActionDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.confirmColor,
    required this.onCancel,
    required this.onConfirm,
  });

  /// Shows the dialog. Call [onCancel] / [onConfirm] from callbacks; typically
  /// Navigator.pop(context) then your logic in [onConfirm].
  static Future<void> show(
    BuildContext context, {
    required Widget icon,
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onCancel,
    required VoidCallback onConfirm,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ConfirmActionDialog(
        icon: icon,
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        confirmColor: confirmColor,
        onCancel: onCancel,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
        backgroundColor: transparentColor,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: black50,
                blurRadius: 16,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              SizedBox(height: 10.h),
              Text(
                title,
                style: BlackTitle.display5(context).copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6.h),
              Text(
                message,
                style: GreyLabel.display5(context).copyWith(
                  fontSize: 12.sp,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: MainButton(
                      label: cancelLabel,
                      color: textFieldColor,
                      height: 33.h,
                      padding: 4.h,
                      labelStyle: BlackTitle.display5(context).copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      onTap: onCancel,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: MainButton(
                      label: confirmLabel,
                      color: confirmColor,
                      height: 33.h,
                      padding: 4.h,
                      labelStyle: WhiteTitle.display5(context).copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      onTap: onConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
