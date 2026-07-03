import 'package:flutter/material.dart';

// Primary & brand
const Color mainColor = Color(0xFF0FA37F);
const Color primaryHexColor = Color(0xFF0FA37F);
const Color primaryLight = Color(0x1A0FA37F);
const Color skyColor = Color(0xFF0EA5E9);
const Color skyBg = Color(0x1A0EA5E9);
const Color blueColor = Color(0xFF0EA5E9);

// Neutrals
const Color blackColor = Color(0xFF09090B);
const Color whiteColor = Color(0xFFFFFFFF);
const Color greyTextColor = Color(0xFF71717A);
const Color darkLabelColor = Color(0xFF3D3D3D);
const Color transparentColor = Colors.transparent;

// Semantic
const Color redColor = Color(0xFFEF4444);
const Color textFieldColor = Color(0xFFF4F4F5);
const Color textFieldEnterColor = Color(0xFFF4F4F5);

// Surface & text
const Color background = Color(0xFFFFFFFF);
const Color foreground = Color(0xFF09090B);
const Color mutedForeground = Color(0xFF71717A);
const Color borderColor = Color(0xFFE4E4E7);
const Color secondary = Color(0xFFF4F4F5);

// White opacities
const Color white10 = Color(0x1AFFFFFF);
const Color white15 = Color(0x26FFFFFF);
const Color white20 = Color(0x33FFFFFF);
const Color white25 = Color(0x40FFFFFF);
const Color white30 = Color(0x4DFFFFFF);
const Color white50 = Color(0x80FFFFFF);
const Color white60 = Color(0x99FFFFFF);
 Color white70 =whiteColor.withValues(alpha: 0.65);

// Black opacity
const Color black50 = Color(0x80000000);

// Skeleton (grey with alpha — use in skeleton loaders)
const Color skeletonGreyLight = Color(0x3371717A); // greyTextColor alpha 0.2
const Color skeletonGreyDark = Color(0x4D71717A);  // greyTextColor alpha 0.3
Color footerNavBarColor = whiteColor;  // greyTextColor alpha 0.3

// Amber (tests, payment, badges)
const Color amber = Color(0xFFF59E0B);
const Color amberBg = Color(0x1AF59E0B);
const Color amberMuted = Color(0x66F59E0B);

// Blue variants
const Color blueDark = Color(0xFF0284C7);

// Tag colors (recent results)
const Color tagBgBlue = Color(0xFFE0F2FE);
const Color tagBgPurple = Color(0xFFF3E8FF);
const Color tagBgGreen = Color(0xFFDCFCE7);
const Color tagTextBlue = Color(0xFF0369A1);
const Color tagTextPurple = Color(0xFF7C3AED);
const Color tagTextGreen = Color(0xFF166534);

// Gradients (as lists for LinearGradient)
const List<Color> gradientPrimary = [Color(0xFF0FA37F), Color(0xFF059669)];
const List<Color> gradientHero = [Color(0xFF0EA5E9), Color(0xFF0FA37F)];
const List<Color> gradientWarm = [Color(0xFFF59E0B), Color(0xFFEF4444)];
const List<Color> gradientBlueDark = [blueColor, blueDark];
