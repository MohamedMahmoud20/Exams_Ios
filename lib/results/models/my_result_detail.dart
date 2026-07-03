/// Bilingual label from API (value = ar, value_en = en).
class BilingualValue {
  final String ar;
  final String en;

  const BilingualValue({required this.ar, required this.en});
  String get(String lang) => lang == 'ar' ? ar : en;
}

/// Full result detail from GET /my-results/:id.
class MyResultDetail {
  final String id;
  final String testType; // 'disc' | 'holland' | 'herrmann'
  final String date;
  final String examNameEn;
  final String examNameAr;
  final String typeLabelEn;
  final String typeLabelAr;
  final String descriptionEn;
  final String descriptionAr;
  final List<BilingualValue> strengths;
  final List<BilingualValue> weaknesses;
  final List<BilingualValue> fields;
  final List<BilingualValue> careers;
  final List<BilingualValue> developmentTips;

  const MyResultDetail({
    required this.id,
    required this.testType,
    required this.date,
    required this.examNameEn,
    required this.examNameAr,
    required this.typeLabelEn,
    required this.typeLabelAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.strengths,
    required this.weaknesses,
    required this.fields,
    required this.careers,
    required this.developmentTips,
  });

  String typeLabel(String lang) => lang == 'ar' ? typeLabelAr : typeLabelEn;
  String description(String lang) => lang == 'ar' ? descriptionAr : descriptionEn;
  String examName(String lang) => lang == 'ar' ? examNameAr : examNameEn;
}
