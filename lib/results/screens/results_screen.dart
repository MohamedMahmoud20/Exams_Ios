import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../app_manager/local_data.dart';
import '../../common/main_header.dart';
import '../../utilities/app_functions.dart';
import '../cubit/results_cubit.dart';
import '../models/my_result_list_item.dart';
import '../skeleton/results_screen_skeleton.dart';
import '../state/results_state.dart';
import '../widgets/results_list_widgets.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final ResultsCubit _cubit;

  @override
  void initState() {
    super.initState();
    // Results are fetched here: ResultsCubit.load() -> ResultsApiService.getMyResults (GET /my-results)
    _cubit = ResultsCubit()..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final lang = isRTL ? 'ar' : 'en';

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: background,
        body: BlocBuilder<ResultsCubit, ResultsState>(
            builder: (context, state) {
              final resultsList = state is ResultsLoadedState ? state.results.where((r) => r.id.isNotEmpty).toList() : <MyResultListItem>[];
              final count = resultsList.length;

              return PopScope(
                canPop: false,
                child: Column(
                  children: [
                    MainHeader(
                      title: 'nav_results'.tr,
                      subtitle: '$count ${'home_completedTests'.tr}',
                      icon: LucideIcons.chartColumn,
                    ),
                    Expanded(
                      child: state is ResultsLoadingState || state is ResultsInitialState
                          ? RefreshIndicator(
                              onRefresh: () => _cubit.load(),
                              color: mainColor,
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                                child: Skeletonizer(
                                  enabled: true,
                                  child: const ResultsScreenSkeleton(),
                                ),
                              ),
                            )
                          : state is ResultsErrorState
                              ? RefreshIndicator(
                                  onRefresh: () => _cubit.load(),
                                  color: mainColor,
                                  child: SingleChildScrollView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.5,
                                      child: Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                                          child: Text(
                                            (state).message,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : count == 0
                                  ? EmptyState(isRTL: isRTL)
                                  : RefreshIndicator(
                                      onRefresh: () => _cubit.load(),
                                      color: mainColor,
                                      child: ResultsList(resultsList: resultsList, isRTL: isRTL, lang: lang),
                                    ),
                    ),
                  ],
                ),
              );
            },
        ),
      ),
    );
  }
}
