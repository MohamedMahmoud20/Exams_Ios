import 'exam_model.dart';

/// Question from API: question_ar, question_en, types.
class ExamQuestion {
  final String questionAr;
  final String questionEn;
  final List<String> types;

  const ExamQuestion({required this.questionAr, required this.questionEn, required this.types});

  String text(String lang) => lang == 'ar' ? questionAr : questionEn;

  factory ExamQuestion.fromJson(Map<String, dynamic> json) => ExamQuestion(
        questionAr: json['question_ar'] as String? ?? '',
        questionEn: json['question_en'] as String? ?? '',
        types: (json['types'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      );
}

class ExamDetail {
  final String id;
  final ExamName name;
  final ExamDescription description;
  final ExamIllustration illustration;
  final num price;
  final List<int> answers;
  final List<String> types;
  final ExamEstimatedTime estimatedTime;
  final int questionCount;
  final String bought;
  final bool isTaken;
  final List<ExamQuestion> questions;

  const ExamDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.illustration,
    required this.price,
    required this.answers,
    required this.types,
    required this.estimatedTime,
    required this.questionCount,
    required this.bought,
    required this.isTaken,
    required this.questions,
  });

  bool get isFree => bought == 'free';
  bool get isPaid => price > 0;
  bool get isBought => bought == 'yes' || bought == 'free';
  bool get isDone => isTaken;
  List<int> get answerScale => answers.isNotEmpty ? answers : [1, 2, 3, 4, 5];

  Exam toExam() => Exam(
        id: id,
        name: name,
        description: description,
        illustration: illustration,
        price: price,
        answers: answers,
        types: types,
        estimatedTime: estimatedTime,
        questionCount: questionCount,
        bought: bought,
        isTaken: isTaken,
      );

  factory ExamDetail.fromJson(Map<String, dynamic> json) => ExamDetail(
        id: json['_id'] as String? ?? json['id'] as String? ?? '',
        name: ExamName.fromJson((json['name'] as Map<String, dynamic>?) ?? {}),
        description: ExamDescription.fromJson(
            (json['description'] as Map<String, dynamic>?) ?? {}),
        illustration: ExamIllustration.fromJson(
            (json['illustration'] as Map<String, dynamic>?) ?? {}),
        price: (json['price'] as num?) ?? 0,
        answers: (json['answers'] as List<dynamic>?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [],
        types: (json['types'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        estimatedTime: ExamEstimatedTime.fromJson(
            (json['estimatedTime'] as Map<String, dynamic>?) ?? {}),
        questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
        bought: (json['bought'] as String?)?.toLowerCase() ?? 'free',
        isTaken: json['isTaken'] == true,
        questions: (json['questions'] as List<dynamic>?)
                ?.map((e) => ExamQuestion.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class ExamDetailResponse {
  final String status;
  final ExamDetail data;
  const ExamDetailResponse({required this.status, required this.data});
  factory ExamDetailResponse.fromJson(Map<String, dynamic> json) =>
      ExamDetailResponse(
        status: json['status'] as String? ?? '',
        data: ExamDetail.fromJson(
            (json['data'] as Map<String, dynamic>?) ?? {}),
      );
}
