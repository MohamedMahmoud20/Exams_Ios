/// Full model for a single test result (matches React TestResult).
class TestResultDetails {
  final String explanation;
  final String explanationAr;
  final List<String> suggestedFields;
  final List<String> suggestedFieldsAr;
  final List<String> suggestedCareers;
  final List<String> suggestedCareersAr;

  const TestResultDetails({
    required this.explanation,
    required this.explanationAr,
    required this.suggestedFields,
    required this.suggestedFieldsAr,
    required this.suggestedCareers,
    required this.suggestedCareersAr,
  });

  Map<String, dynamic> toJson() => {
        'explanation': explanation,
        'explanationAr': explanationAr,
        'suggestedFields': suggestedFields,
        'suggestedFieldsAr': suggestedFieldsAr,
        'suggestedCareers': suggestedCareers,
        'suggestedCareersAr': suggestedCareersAr,
      };

  factory TestResultDetails.fromJson(Map<String, dynamic> json) =>
      TestResultDetails(
        explanation: json['explanation'] as String? ?? '',
        explanationAr: json['explanationAr'] as String? ?? '',
        suggestedFields: (json['suggestedFields'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        suggestedFieldsAr: (json['suggestedFieldsAr'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        suggestedCareers: (json['suggestedCareers'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        suggestedCareersAr: (json['suggestedCareersAr'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
}

class TestResultModel {
  final String id;
  final String testType;
  final String resultType;
  final TestResultDetails resultDetails;
  final String date;
  final List<String> answers;

  const TestResultModel({
    required this.id,
    required this.testType,
    required this.resultType,
    required this.resultDetails,
    required this.date,
    required this.answers,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'testType': testType,
        'resultType': resultType,
        'resultDetails': resultDetails.toJson(),
        'date': date,
        'answers': answers,
      };

  factory TestResultModel.fromJson(Map<String, dynamic> json) =>
      TestResultModel(
        id: json['id'] as String? ?? '',
        testType: json['testType'] as String? ?? '',
        resultType: json['resultType'] as String? ?? '',
        resultDetails: TestResultDetails.fromJson(
            (json['resultDetails'] as Map<String, dynamic>?) ?? {}),
        date: json['date'] as String? ?? '',
        answers: (json['answers'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
}
