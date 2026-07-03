import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../app_manager/local_data.dart';
import '../utilities/app_functions.dart';
import 'clickable_widget.dart';
import '../utilities/text_style.dart';

class MainTextField extends StatelessWidget {
  final String? label;
  final String? headerText;
  final int? maxLines;
  final void Function()? onTapEye;
  final TextEditingController? controller;
  final String? initialValue;
  final bool? isObscure, isEnabled, showPassword, isPassword, isHeaderText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Color? borderColor;
  final Function(String)? onChange, onSubmit;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon, prefixIcon;
  final GlobalKey<FormFieldState>? fieldKey;
  final int? focusOrder;

  const MainTextField({
    super.key,
    this.label,
    this.headerText,
    this.controller,
    this.initialValue,
    this.isObscure = false,
    this.isEnabled = true,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.onChange,
    this.validator,
    this.inputFormatters,
    this.suffixIcon,
    this.prefixIcon,
    this.onTapEye,
    this.showPassword,
    this.isPassword,
    this.borderColor,
    this.maxLines,
    this.onSubmit,
    this.isHeaderText = false,
    this.fieldKey,
    this.focusOrder,
  });

  @override
  Widget build(BuildContext context) {
    bool isArabic = localeIsRTL();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isHeaderText == true && headerText != null
            ? Column(
                children: [
                  Align(
                    alignment:
                        isArabic ? Alignment.centerRight : Alignment.centerLeft,
                    child: Text(
                      headerText ?? "",
                      style: BlackTitle.display5(context).copyWith(fontWeight: FontWeight.w600, fontSize: 10.sp,color: greyTextColor),
                    ),
                  ),
                  SizedBox(height: 5.h),
                ],
              )
            : SizedBox(),
        _buildTextField(context, isArabic),
        SizedBox(height: 10.h),
      ],
    );
  }

  Widget _buildTextField(BuildContext context, bool isArabic) {
    final bool obscure = isPassword == true
        ? !(showPassword ?? false)
        : (isObscure ?? false);
    final textField = TextFormField(
      key: fieldKey,
      onTapUpOutside: (details) => FocusManager.instance.primaryFocus?.unfocus(),
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      obscureText: obscure,
      enabled: isEnabled ?? true,
      keyboardType: keyboardType,
      textInputAction: textInputAction ?? (maxLines != null && maxLines! > 1 ? TextInputAction.newline : TextInputAction.done),
      inputFormatters: inputFormatters,
      textAlign: isArabic ? TextAlign.right : TextAlign.left,
      validator: validator,
      style: BlackTitle.display5(context).copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 15.sp,
      ),
      onChanged: onChange,
      onFieldSubmitted: onSubmit,
      maxLines: maxLines ?? 1,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: GreyLabel.display5(context).copyWith(fontWeight: FontWeight.w400, fontSize: 13.sp,),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h,),
        filled: true,
        fillColor: textFieldEnterColor,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon ?? (isPassword == true ? ClickableWidget(
                    onTap: onTapEye!,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: Icon(
                        showPassword == true ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: greyTextColor,
                        size: 17.sp,
                      ),
                    ),
                  ) : null),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: borderColor != null ? BorderSide(color: borderColor!, width: 1) : BorderSide(color: greyTextColor, width: 0.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: borderColor != null ? BorderSide(color: borderColor!, width: 0) : BorderSide(color: transparentColor, width: 0.0),
          borderRadius: BorderRadius.circular(15.r),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: borderColor != null ? BorderSide(color: borderColor!, width: 0) : BorderSide(color: greyTextColor, width: 0.0),
          borderRadius: BorderRadius.circular(10.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: borderColor != null ? BorderSide(color: borderColor!, width: 0) : BorderSide(color: greyTextColor, width: 0.0),
          borderRadius: BorderRadius.circular(12.r),
        ),
        errorBorder: OutlineInputBorder(borderSide: BorderSide(color: redColor, width: 1), borderRadius: BorderRadius.circular(8.r),),
        focusedErrorBorder: OutlineInputBorder(borderSide: BorderSide(color: redColor, width: 1), borderRadius: BorderRadius.circular(8.r),),
      ),
    );

    if (focusOrder != null) {
      return FocusTraversalOrder(
        order: NumericFocusOrder(focusOrder!.toDouble()),
        child: textField,
      );
    }
    return textField;
  }
}