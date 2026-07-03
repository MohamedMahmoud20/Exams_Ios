/// Models for GET /exams API response.

class ExamName {
  final String en;
  final String ar;
  const ExamName({required this.en, required this.ar});
  factory ExamName.fromJson(Map<String, dynamic> json) => ExamName(
    en: json['en'] as String? ?? '',
    ar: json['ar'] as String? ?? '',
  );
}

class ExamDescription {
  final String en;
  final String ar;
  const ExamDescription({required this.en, required this.ar});
  factory ExamDescription.fromJson(Map<String, dynamic> json) =>
      ExamDescription(
        en: json['en'] as String? ?? '',
        ar: json['ar'] as String? ?? '',
      );
}

class ExamIllustration {
  final String questionAr;
  final String questionEn;
  final String answerAr;
  final String answerEn;
  const ExamIllustration({
    required this.questionAr,
    required this.questionEn,
    required this.answerAr,
    required this.answerEn,
  });
  factory ExamIllustration.fromJson(Map<String, dynamic> json) =>
      ExamIllustration(
        questionAr: json['question_ar'] as String? ?? '',
        questionEn: json['question_en'] as String? ?? '',
        answerAr: json['answer_ar'] as String? ?? '',
        answerEn: json['answer_en'] as String? ?? '',
      );
}

class ExamEstimatedTime {
  final int min;
  final int max;
  const ExamEstimatedTime({required this.min, required this.max});
  factory ExamEstimatedTime.fromJson(Map<String, dynamic> json) =>
      ExamEstimatedTime(
        min: (json['min'] as num?)?.toInt() ?? 0,
        max: (json['max'] as num?)?.toInt() ?? 0,
      );
}

/// Purchase provider values from GET /exams.
const String purchaseProviderAppleIap = 'apple_iap';
const String purchaseProviderGoogleIap = 'google_iap';
const String purchaseProviderHyperpay = 'hyperpay';

class Exam {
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
  final String appleProductId;
  final String googleProductId;
  final bool iosPurchaseAvailable;
  final String androidPurchaseProvider;
  final String iosPurchaseProvider;

  const Exam({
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
    this.isTaken = false,
    this.appleProductId = '',
    this.googleProductId = '',
    this.iosPurchaseAvailable = false,
    this.androidPurchaseProvider = '',
    this.iosPurchaseProvider = '',
  });

  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
    id: json['_id'] as String? ?? '',
    name: ExamName.fromJson((json['name'] as Map<String, dynamic>?) ?? {}),
    description: ExamDescription.fromJson(
      (json['description'] as Map<String, dynamic>?) ?? {},
    ),
    illustration: ExamIllustration.fromJson(
      (json['illustration'] as Map<String, dynamic>?) ?? {},
    ),
    price: (json['price'] as num?) ?? 0,
    answers:
        (json['answers'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        [],
    types:
        (json['types'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
        [],
    estimatedTime: ExamEstimatedTime.fromJson(
      (json['estimatedTime'] as Map<String, dynamic>?) ?? {},
    ),
    questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
    bought: (json['bought'] as String?)?.toLowerCase() ?? 'free',
    isTaken: json['isTaken'] == true,
    appleProductId: json['appleProductId'] as String? ?? '',
    googleProductId: json['googleProductId'] as String? ?? '',
    iosPurchaseAvailable: json['iosPurchaseAvailable'] == true,
    androidPurchaseProvider:
        (json['androidPurchaseProvider'] as String?)?.toLowerCase() ?? '',
    iosPurchaseProvider:
        (json['iosPurchaseProvider'] as String?)?.toLowerCase() ?? '',
  );

  /// Free to take (no payment required). API: `"free"`.
  bool get isFree => bought == 'free';

  /// Paid exam (`price` > 0).
  bool get isPaid => price > 0;

  /// User has purchased or grant access. API: `"yes"` or `"free"`.
  bool get isBought => bought == 'yes' || bought == 'free';

  /// Not purchased yet for a paid exam. API: `"no"`.
  bool get isNotPurchased => bought == 'no';

  /// User may open/start this exam (free, or bought).
  bool get hasAccess => !isPaid || isBought;

  /// User has completed this exam at least once (`isTaken` from GET /exams).
  bool get isDone => isTaken;

  /// Apple IAP is configured and available for this exam.
  bool get supportsAppleIap =>
      iosPurchaseProvider == purchaseProviderAppleIap &&
      iosPurchaseAvailable &&
      appleProductId.trim().isNotEmpty;

  /// Google Play IAP is configured for this exam.
  bool get supportsGoogleIap =>
      androidPurchaseProvider == purchaseProviderGoogleIap &&
      googleProductId.trim().isNotEmpty;
}

class PaginationInfo {
  final int totalPages;
  final int totalCount;
  final int currentPage;
  final int currentPageCount;
  final int limit;

  const PaginationInfo({
    required this.totalPages,
    required this.totalCount,
    required this.currentPage,
    required this.currentPageCount,
    required this.limit,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) => PaginationInfo(
    totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
    currentPageCount: (json['currentPageCount'] as num?)?.toInt() ?? 0,
    limit: (json['limit'] as num?)?.toInt() ?? 10,
  );
}

class ExamsResponse {
  final String status;
  final String message;
  final PaginationInfo pagination;
  final List<Exam> data;

  const ExamsResponse({
    required this.status,
    required this.message,
    required this.pagination,
    required this.data,
  });

  factory ExamsResponse.fromJson(Map<String, dynamic> json) => ExamsResponse(
    status: json['status'] as String? ?? '',
    message: json['message'] as String? ?? '',
    pagination: PaginationInfo.fromJson(
      (json['pagination'] as Map<String, dynamic>?) ?? {},
    ),
    data:
        (json['data'] as List<dynamic>?)
            ?.map((e) => Exam.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
  );
}

class AppleIapTier {
  final num price;
  final String appleProductId;

  const AppleIapTier({required this.price, required this.appleProductId});

  factory AppleIapTier.fromJson(Map<String, dynamic> json) => AppleIapTier(
    price: (json['price'] as num?) ?? 0,
    appleProductId: json['appleProductId'] as String? ?? '',
  );
}

class AppleIapTiersResponse {
  final String status;
  final String message;
  final List<AppleIapTier> tiers;
  final bool configured;

  const AppleIapTiersResponse({
    required this.status,
    required this.message,
    required this.tiers,
    required this.configured,
  });

  factory AppleIapTiersResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return AppleIapTiersResponse(
      status: json['status'] as String? ?? '',
      message: json['message'] as String? ?? '',
      tiers:
          (data['tiers'] as List<dynamic>?)
              ?.map((e) => AppleIapTier.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      configured: data['configured'] == true,
    );
  }
}
