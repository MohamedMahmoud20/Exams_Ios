/// One result in the list from GET /my-results.
class MyResultListItem {
  final String id;
  final String testType; // 'disc' | 'holland' | 'herrmann'
  final String date;
  final String code;
  final String titleEn;
  final String titleAr;

  const MyResultListItem({
    required this.id,
    required this.testType,
    required this.date,
    required this.code,
    required this.titleEn,
    required this.titleAr,
  });

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
}
