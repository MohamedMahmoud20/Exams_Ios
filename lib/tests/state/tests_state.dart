import '../models/exam_model.dart';
import '../models/exam_detail_model.dart';

abstract class TestsState {}

class TestsLoadingState extends TestsState {}

class TestsLoadedState extends TestsState {
  final List<Exam> exams;
  final String? activeExamId;
  final List<String> completedExamIds;
  final List<String> unlockedExamIds;

  TestsLoadedState({
    required this.exams,
    required this.activeExamId,
    required this.completedExamIds,
    required this.unlockedExamIds,
  });

  Exam? get activeExam =>
      exams.isEmpty ? null : exams.firstWhere((e) => e.id == activeExamId, orElse: () => exams.first);
}

class TestsErrorState extends TestsState {
  final String message;
  TestsErrorState(this.message);
}

/// Single state for test-detail screen: loading, error, or data + optional progress.
class TestDetailsState extends TestsState {
  final ExamDetail? data;
  final String? error;
  final bool loading;
  final int currentIndex;
  final Map<int, int> answers;

  TestDetailsState({
    this.data,
    this.error,
    this.loading = false,
    this.currentIndex = 0,
    this.answers = const {},
  });

  static TestDetailsState get loadingState => TestDetailsState(loading: true);
  static TestDetailsState loaded(ExamDetail d, [int index = 0, Map<int, int>? answers]) =>
      TestDetailsState(data: d, currentIndex: index, answers: answers ?? {});
}

class TestsPaymentSuccessState extends TestsLoadedState {
  TestsPaymentSuccessState({
    required super.exams,
    required super.activeExamId,
    required super.completedExamIds,
    required super.unlockedExamIds,
  });
}

class TestsPaymentErrorState extends TestsLoadedState {
  final String message;
  TestsPaymentErrorState({
    required super.exams,
    required super.activeExamId,
    required super.completedExamIds,
    required super.unlockedExamIds,
    required this.message,
  });
}
