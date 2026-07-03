import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_colors.dart';

/// API base URL for backend.
const String apiBaseUrl = 'https://professional-standards-backend.onrender.com/api';

const String testNameDisc = 'disc';
const String testNameHolland = 'holland';
const String testNameHerrmann = 'herrmann';

const String testNameDiscAr = 'ديسك';
const String testNameHollandAr = 'هولاند';
const String testNameHerrmannAr = 'هيرمان';

/// Order of result sections and default test list (by name).
const List<String> resultTestOrder = [testNameDisc, testNameHolland, testNameHerrmann];

/// Returns true if [name] (English or Arabic) matches the Herrmann test.
bool nameMatchesHerrmann(String name) {
  final n = name.trim();
  final nLower = n.toLowerCase();
  return nLower.contains(testNameHerrmann) || n.contains(testNameHerrmannAr);
}

/// Returns true if [name] (English or Arabic) matches the Holland test.
bool nameMatchesHolland(String name) {
  final n = name.trim();
  final nLower = n.toLowerCase();
  return nLower.contains(testNameHolland) || n.contains(testNameHollandAr);
}

/// Returns true if [name] (English or Arabic) matches the DISC test.
bool nameMatchesDisc(String name) {
  final n = name.trim();
  final nLower = n.toLowerCase();
  return nLower.contains(testNameDisc) || n.contains(testNameDiscAr);
}

/// Resolve canonical test type from a name (English or Arabic). Returns [testNameDisc], [testNameHolland], or [testNameHerrmann]; otherwise returns [name] as-is.
String resolveTestTypeByName(String name) {
  if (nameMatchesHerrmann(name)) return testNameHerrmann;
  if (nameMatchesHolland(name)) return testNameHolland;
  if (nameMatchesDisc(name)) return testNameDisc;
  return name.toLowerCase().trim();
}

class ExamTypeTheme {
  ExamTypeTheme._();

  static const IconData iconDisc = LucideIcons.lightbulb;
  static const IconData iconHolland = LucideIcons.compass;
  static const IconData iconHerrmann = LucideIcons.brain;

  /// Match by name containing the key (English or Arabic: DISC/ديسك, Holland/هولاند, Herrmann/هيرمان). Order: herrmann, holland, disc.
  static IconData iconFor(String name) {
    if (nameMatchesHerrmann(name)) return iconHerrmann;
    if (nameMatchesHolland(name)) return iconHolland;
    if (nameMatchesDisc(name)) return iconDisc;
    return LucideIcons.compass;
  }

  static List<Color> gradientFor(String name) {
    if (nameMatchesHerrmann(name)) return gradientWarm;
    if (nameMatchesHolland(name)) return gradientHero;
    if (nameMatchesDisc(name)) return gradientPrimary;
    return gradientHero;
  }
}

class StorageKeys {
  StorageKeys._();
  static const String results = 'pathfinder_results';
  static const String unlocked = 'pathfinder_unlocked';
  static const String examProgress = 'pathfinder_exam_progress';
}

/// Spacing scale (dp).
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 11;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Border radius scale (dp).
class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double full = 9999;
}
