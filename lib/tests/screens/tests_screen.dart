import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../common/toast_helper.dart';
import '../../home/cubit/home_cubit.dart';
import '../cubit/tests_cubit.dart';
import '../state/tests_state.dart';
import '../widgets/test_screen/tests_error.dart';
import '../widgets/test_screen/tests_list.dart';
import '../widgets/test_screen/tests_skeleton.dart';

class TestsScreen extends StatefulWidget {
  final String? preselectedType;
  const TestsScreen({super.key, this.preselectedType});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  late final TestsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = TestsCubit()..load(preselectedType: widget.preselectedType);
  }

  @override
  void didUpdateWidget(covariant TestsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final p = widget.preselectedType;
    if (p != null && p != oldWidget.preselectedType && p.trim().isNotEmpty) {
      _cubit.setActiveExamByType(p);
      try { context.read<HomeCubit>().clearPreselectedTestType(); } catch (_) {}
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: background,
        body: BlocConsumer<TestsCubit, TestsState>(
          listener: (context, state) {
            if (state is TestsPaymentSuccessState) showToast('tests_paymentSuccess'.tr, isError: false);
            if (state is TestsPaymentErrorState) showToast(state.message.tr, isError: true);
          },
          builder: (context, state) {
            if (state is TestsLoadingState) {
              return TestsSkeleton(onRefresh: () => _cubit.refresh());
            }
            if (state is TestsErrorState) {
              return TestsError(
                message: state.message,
                onRefresh: () => _cubit.refresh(),
              );
            }
            if (state is! TestsLoadedState || state.exams.isEmpty) {
              return TestsSkeleton(onRefresh: () => _cubit.refresh());
            }
            return PopScope(
              canPop: false,
                child: TestsList(state: state, cubit: _cubit));
          },
        ),
      ),
    );
  }
}
