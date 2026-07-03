import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' as intl;

import '../home/cubit/home_cubit.dart';
import '../profile/screens/more_screen.dart';
import '../services/helper/shared_preferences.dart';
import '../tests/screens/tests_screen.dart';

/// Whether current locale is RTL (Arabic).
bool localeIsRTL() => Get.locale?.languageCode == 'ar';

/// Text direction from current locale.
TextDirection textDirectionFromLocale() => localeIsRTL() ? TextDirection.rtl : TextDirection.ltr;

/// Current language code: 'ar' or 'en'.
String currentLang() => localeIsRTL() ? 'ar' : 'en';

/// Format date string for display (e.g. "Mar 2, 2025").
String formatDate(String dateStr, String locale) {
  try {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
    final localeTag = locale == 'ar' ? 'ar' : 'en';
    return intl.DateFormat.yMMMd(localeTag).format(d);
  } catch (_) {
    return dateStr;
  }
}

Future<void> loadLastEmailIntoField(
  BuildContext context,
  TextEditingController controller,
  void Function(void Function()) setState,
) async {
  final email = await SharedPreference.getLastLoginEmail();
  if (context.mounted && email != null && email.isNotEmpty) {
    controller.text = email;
    setState(() {});
  }
}

double userNameFontSize(String value) {
  final length = value.trim().length;
  if (length < 10) return 15.sp;
  if (length < 15) return 15.sp;
  if (length < 20) return 14.sp;
  if (length < 25) return 11.sp;
  return 11.sp;
}