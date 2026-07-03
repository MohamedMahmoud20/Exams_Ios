import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../app_manager/local_data.dart';
import '../../common/main_header.dart';
import '../cubit/home_cubit.dart';
import '../state/home_states.dart';
import '../skeleton/home_screen_skeleton.dart';
import '../widgets/did_you_know_section.dart';
import '../widgets/explore_tests_section.dart';
import '../widgets/professional_standards_card.dart';
import '../widgets/recent_results_section.dart';
import '../widgets/start_exam_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          curr is HomeInitialState ||
          curr is HomeLoadingState ||
          curr is HomeLoadedState ||
          curr is HomeTabChangedState,
      builder: (context, state) {
        final cubit = HomeCubit.get(context);

        // Only full-screen skeleton before first payload. Other states (incl. [HomeTabChangedState])
        // still use cubit fields so the home tab never goes blank after tab changes or offline refresh.
        if (state is HomeInitialState || state is HomeLoadingState) {
          return Scaffold(
            backgroundColor: background,
            body: RefreshIndicator(
              onRefresh: () => cubit.refresh(),
              color: mainColor,
              child: PopScope(
                canPop: false,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: MainHeader(
                        title: 'home_welcome'.tr.replaceAll('{{name}}', '-----'),
                        subtitle: 'home_discoverFuture'.tr,
                        icon: LucideIcons.compass,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Skeletonizer(
                          enabled: true,
                          child: const HomeScreenSkeleton(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final userName = cubit.userName;
        final testsCompleted = cubit.testsCompleted;
        final totalTests = cubit.totalTests;
        final progress = cubit.journeyProgress;
        final discUnlocked = cubit.discUnlocked;
        final hollandUnlocked = cubit.hollandUnlocked;
        final herrmannUnlocked = cubit.herrmannUnlocked;
        final discCompleted = cubit.discCompleted;
        final hollandCompleted = cubit.hollandCompleted;
        final herrmannCompleted = cubit.herrmannCompleted;
        final allComplete = cubit.allComplete;
        final recentResults = cubit.recentResults;

        return Scaffold(
          backgroundColor: background,
          body: RefreshIndicator(
            onRefresh: () => cubit.refresh(),
            color: mainColor,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: MainHeader(
                    title: 'home_welcome'.tr.replaceAll('{{name}}', userName),
                    subtitle: 'home_discoverFuture'.tr,
                    icon: LucideIcons.compass,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 10.h),
                        ProfessionalStandardsCard(
                          userName: userName,
                          testsCompleted: testsCompleted,
                          totalTests: totalTests,
                          progress: progress,
                          discUnlocked: discUnlocked,
                          hollandUnlocked: hollandUnlocked,
                          herrmannUnlocked: herrmannUnlocked,
                          discCompleted: discCompleted,
                          hollandCompleted: hollandCompleted,
                          herrmannCompleted: herrmannCompleted,
                        ),
                        if (testsCompleted == 0)
                          StartExamCard(
                            onTap: () => cubit.setTabIndex(1),
                            allComplete: allComplete,
                          ),
                        SizedBox(height:testsCompleted == 0 ? 0 : 10.h),
                        ExploreTestsSection(
                          onViewAll: () => cubit.setTabIndex(1),
                          onCardTap: (testType) => cubit.setTabIndex(1, preselectedTestType: testType),
                          discCompleted: discCompleted,
                          hollandCompleted: hollandCompleted,
                          herrmannCompleted: herrmannCompleted,
                        ),
                        SizedBox(height: 10.h),
                        if (recentResults.isNotEmpty)
                          RecentResultsSection(
                            results: recentResults,
                            onViewAll: () => cubit.setTabIndex(2),
                          ),
                         DidYouKnowSection(),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
