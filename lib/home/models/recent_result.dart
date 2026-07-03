class RecentResult {
  final String id;
  final String testNameEn;
  final String testNameAr;
  final String tagEn;
  final String tagAr;
  final String tagColor;
  final String date;

  const RecentResult({
    this.id = '',
    this.testNameEn = '',
    this.testNameAr = '',
    this.tagEn = '',
    this.tagAr = '',
    required this.tagColor,
    required this.date,
  });

  /// Display test name in the given language (uses other locale as fallback).
  String displayTestName(bool isArabic) {
    if (isArabic) return testNameAr.isNotEmpty ? testNameAr : testNameEn;
    return testNameEn.isNotEmpty ? testNameEn : testNameAr;
  }

  /// Display tag in the given language (uses other locale as fallback).
  String displayTag(bool isArabic) {
    if (isArabic) return tagAr.isNotEmpty ? tagAr : tagEn;
    return tagEn.isNotEmpty ? tagEn : tagAr;
  }
}
