import 'package:get/get.dart';
import 'dart:ui';
import 'arabic_json.dart';
import 'english_json.dart';
class TranslationService extends Translations {
  static const locale = Locale('ar');
  static const fallbackLocale = Locale('ar');

  @override
  Map<String, Map<String, String>> get keys => {
        'en': englishJson,
        'ar': arabicJson,
      };
}
