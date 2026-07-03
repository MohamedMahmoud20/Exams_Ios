import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app_manager/local_data.dart';
import '../../../app_manager/routes_manager.dart';
import '../../../common/main_header.dart';
import '../../../home/cubit/home_cubit.dart';
import '../../../utilities/app_functions.dart';
import '../../cubit/tests_cubit.dart';
import '../../screens/test_details_screen.dart';
import '../../state/tests_state.dart';
import 'measures_card.dart';
import 'pay_modal.dart';
import 'test_selector_tab.dart';
import 'tests_widget.dart';

/// Loaded state list for the tests screen (tabs + hero + badges + CTA).
class TestsList extends StatelessWidget {
  final TestsLoadedState state;
  final TestsCubit cubit;

  const TestsList({super.key, required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final exams = state.exams;
    final exam = state.activeExam!;
    final theme = getExamTheme(exam);
    final rtl = localeIsRTL();
    final priceLabel = cubit.priceLabelForExam(exam);
    final timeLabel = '${exam.estimatedTime.min}–${exam.estimatedTime.max} min';

    return RefreshIndicator(
      onRefresh: () => cubit.refresh(),
      color: mainColor,
      child: Column(
        children: [
          MainHeader(
            title: 'nav_tests'.tr,
            subtitle: 'home_discoverFuture'.tr,
            icon: LucideIcons.clipboardList,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 120),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeOut,
              transitionBuilder:
                  (c, a) => FadeTransition(
                    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
                    child: c,
                  ),
              child: SingleChildScrollView(
                key: ValueKey(state.activeExamId),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 100.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 10.h,
                      ),
                      child: Row(
                        textDirection:
                            rtl ? TextDirection.rtl : TextDirection.ltr,
                        children:
                            exams.map((e) {
                              final t = getExamTheme(e);
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                  ),
                                  child: TestSelectorTab(
                                    type: e.id,
                                    label: rtl ? e.name.ar : e.name.en,
                                    icon: t.icon,
                                    gradient: t.gradient,
                                    isActive: state.activeExamId == e.id,
                                    isDone: state.completedExamIds.contains(
                                      e.id,
                                    ),
                                    isLocked: cubit.isLocked(e),
                                    isPaid: e.isPaid,
                                    isUnlocked: !cubit.isLocked(e),
                                    priceLabel: cubit.priceLabelForExam(e),
                                    boughtLabel: 'tests_bought'.tr,
                                    freeLabel: 'tests_free'.tr,
                                    onTap: () => cubit.setActiveExamId(e.id),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DetailHero(
                            exam: exam,
                            theme: theme,
                            isDone: state.completedExamIds.contains(exam.id),
                            isLocked: cubit.isLocked(exam),
                            isRTL: rtl,
                            title: rtl ? exam.name.ar : exam.name.en,
                            description:
                                rtl ? exam.description.ar : exam.description.en,
                          ),
                          SizedBox(height: 10.h),
                          MetaBadgesRow(
                            questionCount: exam.questionCount,
                            isPaid: exam.isPaid,
                            isLocked: cubit.isLocked(exam),
                            isUnlocked: !cubit.isLocked(exam),
                            theme: theme,
                            priceLabel: priceLabel,
                            isRTL: rtl,
                            timeLabel: timeLabel,
                          ),
                          SizedBox(height: 10.h),
                          MeasuresCard(
                            exam: exam,
                            theme: theme,
                            isRTL: rtl,
                            questionLabel:
                                rtl
                                    ? exam.illustration.questionAr
                                    : exam.illustration.questionEn,
                            answerText:
                                rtl
                                    ? exam.illustration.answerAr
                                    : exam.illustration.answerEn,
                          ),
                          SizedBox(height: 10.h),
                          CtaButton(
                            isLocked: cubit.isLocked(exam),
                            theme: theme,
                            priceLabel: priceLabel,
                            isRTL: rtl,
                            onTap: () {
                              if (cubit.isLocked(exam)) {
                                showPayModal(
                                  context: context,
                                  exam: exam,
                                  theme: theme,
                                  isRTL: rtl,
                                  cubit: cubit,
                                  onSuccessContinue: () {
                                    final homeCubit = context.read<HomeCubit>();
                                    RoutesManager.navigatorWithoutNavBar(
                                      context,
                                      MultiBlocProvider(
                                        providers: [
                                          BlocProvider.value(value: cubit),
                                          BlocProvider.value(value: homeCubit),
                                        ],
                                        child: TestDetailsScreen(
                                          examId: exam.id,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                final homeCubit = context.read<HomeCubit>();
                                RoutesManager.navigatorWithoutNavBar(
                                  context,
                                  MultiBlocProvider(
                                    providers: [
                                      BlocProvider.value(value: cubit),
                                      BlocProvider.value(value: homeCubit),
                                    ],
                                    child: TestDetailsScreen(examId: exam.id),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
