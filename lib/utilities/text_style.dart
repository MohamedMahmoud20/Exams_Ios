import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_manager/local_data.dart';

/// Single Space Grotesk helper for custom size/color/weight. Use everywhere instead of inline GoogleFonts.spaceGrotesk.
TextStyle spaceStyle(double size, Color color, {FontWeight? w, double? height, double? letterSpacing}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: w ?? FontWeight.w400,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );

/// Alias for [spaceStyle] (results feature and elsewhere).
TextStyle resultTextStyle(double size, Color color, {FontWeight? w, double? height, double? letterSpacing}) =>
    spaceStyle(size, color, w: w, height: height, letterSpacing: letterSpacing);

class BlackTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(13.sp, blackColor);
}

class BigBlackTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(16.sp, blackColor, w: FontWeight.w500);
}

class BlackLabel {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, darkLabelColor);
}

class MainLabel {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, mainColor, w: FontWeight.bold);
}

class MainTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, mainColor, w: FontWeight.bold);
}

class BlueTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, blueColor, w: FontWeight.bold);
}

class GreyTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, greyTextColor);
}

class GreyLabel {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, greyTextColor);
}

class WhiteTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, whiteColor, w: FontWeight.bold);
}

class WhiteLabel {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, whiteColor, w: FontWeight.bold);
}

// Onboarding – splash
class SplashTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(22.sp, whiteColor, w: FontWeight.w700, letterSpacing: -0.5).copyWith(decoration: TextDecoration.none);
}

class SplashTagline {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, white70).copyWith(decoration: TextDecoration.none);
}

// Onboarding – illustration (skip, badge)
class OnboardingSkipText {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, whiteColor, w: FontWeight.w600);
}

class OnboardingBadgeText {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(12.sp, whiteColor, w: FontWeight.w700);
}

// Onboarding – content (slide title, description, CTA)
class SlideTitle {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(21.sp, foreground, w: FontWeight.w700, height: 30 / 24);
}

class SlideDesc {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(13.sp, mutedForeground, height: 22 / 14);
}

class CtaButtonText {
  static TextStyle display5(BuildContext context) =>
      spaceStyle(14.sp, whiteColor, w: FontWeight.w700);
}
