import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../app_manager/local_data.dart';
import '../utilities/text_style.dart';
import 'clickable_widget.dart';
import 'main_loading.dart';

class MainButton extends StatelessWidget {
  final Color? color;
  final Color? borderSideColor;
  final String? label;
  final TextStyle? labelStyle;
  final Color? labelColor;
  final double? padding;
  final double? width;
  final double? height;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  const MainButton({super.key, this.color, this.label, this.padding, this.onTap, this.labelStyle, this.radius, this.width, this.height, this.borderSideColor, this.labelColor, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding ?? 6.h),
      child: ClickableWidget(
        onTap: onTap ?? () {},
        child: Container(
          height: height ?? 40.h,
          width: width ?? double.infinity,
          decoration: BoxDecoration(color: color ?? mainColor, borderRadius: BorderRadius.circular(radius ?? 10.r),
              border: Border.all(color: borderSideColor ?? transparentColor, width: 0.4)),
          child: Center(
              child: isLoading == true ? const MainLoading()
                  : Text(label ?? "", style: labelStyle ?? MainTitle.display5(context).copyWith(color: labelColor ?? mainColor, fontSize: 15.sp, fontWeight: FontWeight.w500),)),
        ),
      ),
    );
  }
}
