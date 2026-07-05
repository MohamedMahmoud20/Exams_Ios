import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/routes_manager.dart';
import '../../common/confirm_action_dialog.dart';
import '../../common/main_header.dart';
import '../../common/toast_helper.dart';
import '../../app_manager/local_data.dart';
import '../../home/cubit/home_cubit.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_functions.dart';
import '../../results/screens/result_detail_screen.dart';
import '../../services/helper/error_handler.dart';
import '../cubit/tests_cubit.dart';
import '../state/tests_state.dart';
import '../widgets/test_details_screen/bottom_nav.dart';
import '../widgets/test_details_screen/progress_bar.dart';
import '../widgets/test_details_screen/question_card.dart';
import '../widgets/test_details_screen/scale_option_list.dart';
import '../widgets/test_details_screen/test_details_error_view.dart';
import '../widgets/test_details_screen/test_details_skeleton_view.dart';
import '../widgets/test_screen/tests_widget.dart';

class TestDetailsScreen extends StatefulWidget {
  final String examId;
  const TestDetailsScreen({super.key, required this.examId});

  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TestsCubit>().loadExamDetail(widget.examId);
  }

  void _goBack(int currentIndex, Map<int, int> answers) {
    context.read<TestsCubit>().saveExamProgress(widget.examId, currentIndex, answers);
    context.read<TestsCubit>().restoreListState();
    RoutesManager.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final lang = isRTL ? 'ar' : 'en';
    final cubit = context.read<TestsCubit>();

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: background,
        body: BlocBuilder<TestsCubit, TestsState>(
          buildWhen: (p, c) => c is TestDetailsState,
          builder: (context, state) {
            if (state is! TestDetailsState) return const SizedBox.shrink();
            if (state.loading) return const TestDetailsSkeletonView();
            if (state.error != null) return TestDetailsErrorView(message: state.error!, onBack: () => _goBack(0, {}));
            final detail = state.data;
            if (detail == null) return const SizedBox.shrink();
            final questions = detail.questions;
            final total = questions.isNotEmpty ? questions.length : detail.questionCount;
            if (questions.isEmpty) return TestDetailsErrorView(message: 'tests_noQuestions'.tr, onBack: () => _goBack(0, {}));

            final currentIndex = state.currentIndex;
            final answers = state.answers;
            final question = questions[currentIndex];
            final theme = getExamTheme(detail.toExam());
            final scale = detail.answerScale;

            return PopScope(
              canPop: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MainHeader(
                    title: lang == 'ar' ? detail.name.ar : detail.name.en,
                    subtitle: '${'tests_question'.tr} ${currentIndex + 1} ${'tests_of'.tr} $total',
                    icon: theme.icon,
                    gradient: theme.gradient,
                    showBack: true,
                    onBack: () => _goBack(currentIndex, answers),
                  ),
                  ProgressBar(current: currentIndex + 1, total: total , color: theme.gradient.first,),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          QuestionCard(
                            questionNumber: currentIndex + 1,
                            questionText: question.text(lang),
                            gradient: theme.gradient,
                          ),
                          SizedBox(height: 10.h),
                          ScaleOptionList(
                            scaleValues: scale,
                            selectedValue: answers[currentIndex],
                            accentColor: theme.gradient.first,
                            onSelect: (v) {
                              final newAnswers = Map<int, int>.from(answers)..[currentIndex] = v;
                              cubit.saveExamProgress(widget.examId, currentIndex, newAnswers);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  BottomNav(
                    isFirst: currentIndex == 0,
                    isLast: currentIndex == total - 1,
                    canNext: answers.containsKey(currentIndex),
                    accentColor: theme.gradient.first,
                    onBack: currentIndex == 0 ? null : () => cubit.saveExamProgress(widget.examId, currentIndex - 1, answers),
                    onEnd: () => _showEndDialog(context),
                    onNext: currentIndex == total - 1 ? () => _showSubmitDialog(context, accentColor: theme.gradient.first) : (answers.containsKey(currentIndex) ? () => cubit.saveExamProgress(widget.examId, currentIndex + 1, answers) : null),
                    nextLabel: currentIndex == total - 1 ? 'tests_submit'.tr : 'tests_next'.tr,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showSubmitDialog(BuildContext context, {required Color accentColor}) {
    ConfirmActionDialog.show(
      context,
      icon: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: accentColor.withValues(alpha: 0.12),
        ),
        child: Icon(Icons.check_circle_outline_rounded, size: 22.sp, color: accentColor),
      ),
      title: 'tests_submitExamTitle'.tr,
      message: 'tests_submitExamConfirm'.tr,
      cancelLabel: 'tests_cancel'.tr,
      confirmLabel: 'tests_submit'.tr,
      confirmColor: accentColor,
      onCancel: () => Navigator.of(context).pop(),
      onConfirm: () async {
        Navigator.of(context).pop();
        final testsCubit = context.read<TestsCubit>();
        final homeCubit = HomeCubit.get(context);
        final isComplete = await testsCubit.hasCompleteAnswers(widget.examId);
        if (!mounted) return;
        if (!isComplete) {
          showToast('tests_completeAllQuestions'.tr, isError: true);
          return;
        }
        try {
          final resultId = await testsCubit.submitExam(widget.examId);
          if (!mounted) return;
          if (resultId == null || resultId.isEmpty) {
            showToast('tests_submitError'.tr, isError: true);
            return;
          }
          showToast('tests_submitSuccess'.tr, isError: false);
          testsCubit.restoreListState();
          await homeCubit.loadHome();
          if (!context.mounted) return;
          RoutesManager.navigatorReplace(
            context,
            ResultDetailScreen(resultId: resultId),
          );
        } catch (e) {
          if (!mounted) return;
          showToast(ErrorHandler.handleError(e), isError: true);
        }
      },
    );
  }

  void _showEndDialog(BuildContext context) {
    ConfirmActionDialog.show(
      context,
      icon: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: redColor.withValues(alpha: 0.12),
        ),
        child: Icon(Icons.warning_amber_rounded, size: 22.sp, color: redColor),
      ),
      title: 'tests_endExamTitle'.tr,
      message: 'tests_endExamConfirm'.tr,
      cancelLabel: 'tests_cancel'.tr,
      confirmLabel: 'tests_endExam'.tr,
      confirmColor: redColor,
      onCancel: () => Navigator.of(context).pop(),
      onConfirm: () {
        Navigator.of(context).pop();
        final cubit = context.read<TestsCubit>();
        cubit.clearExamProgress(widget.examId);
        cubit.restoreListState();
        RoutesManager.pop(context);
      },
    );
  }
}
