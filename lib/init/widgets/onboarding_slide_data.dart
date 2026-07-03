import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app_manager/local_data.dart';

class SlideData {
  final String key;
  final IconData icon;
  final List<Color> gradientColors;
  final String titleKey;
  final String descKey;

  const SlideData({
    required this.key,
    required this.icon,
    required this.gradientColors,
    required this.titleKey,
    required this.descKey,
  });
}

const List<SlideData> onboardingSlides = [
  SlideData(
    key: 's1',
    icon: LucideIcons.compass,
    gradientColors: gradientHero,
    titleKey: 'onboarding_s1_title',
    descKey: 'onboarding_s1_desc',
  ),
  SlideData(
    key: 's2',
    icon: LucideIcons.clipboardCheck,
    gradientColors: gradientPrimary,
    titleKey: 'onboarding_s2_title',
    descKey: 'onboarding_s2_desc',
  ),
  SlideData(
    key: 's3',
    icon: LucideIcons.trophy,
    gradientColors: gradientWarm,
    titleKey: 'onboarding_s3_title',
    descKey: 'onboarding_s3_desc',
  ),
];
