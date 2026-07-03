import 'dart:io' show Platform;

import '../models/exam_model.dart';

/// Resolves the store product ID for [exam] on the current platform.
String? iapProductIdForExam(Exam exam) {
  if (Platform.isIOS && exam.supportsAppleIap) {
    return exam.appleProductId;
  }
  if (Platform.isAndroid && exam.supportsGoogleIap) {
    return exam.googleProductId;
  }
  return null;
}

/// Whether [exam] can be purchased via in-app purchase on this device.
bool examSupportsIap(Exam exam) => iapProductIdForExam(exam) != null;
