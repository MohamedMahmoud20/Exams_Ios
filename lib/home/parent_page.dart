import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/home_cubit.dart';
import 'state/home_states.dart';
import '../app_manager/local_data.dart';
import '../common/bottom_nav_bar.dart';
import '../utilities/app_functions.dart';

class ParentPage extends StatelessWidget {
  const ParentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_)=>HomeCubit()..loadHome(),
      child: Directionality(
        textDirection: textDirectionFromLocale(),
        child: BlocConsumer<HomeCubit, HomeState>(
          buildWhen: (prev, curr) => curr is HomeTabChangedState || curr is HomeInitialState,
          listener: (context, state) {
            // Add any cross-tab navigation or side-effect logic here (e.g. deep links).
          },
          builder: (context, state) {
            final cubit = context.read<HomeCubit>();
            final index = cubit.selectedTabIndex;
            return Scaffold(
              backgroundColor: background,
              body: PopScope(
                canPop: false,
                child: Navigator(
                  key: cubit.navigatorKeys[index],
                  onGenerateRoute: (_) => MaterialPageRoute(
                    builder: (context) => cubit.screenForIndex(cubit, index),
                  ),
                ),
              ),
              floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
              bottomNavigationBar: BottomNavBar(
                selectedIndex: index,
                onTap: (i) {
                  if(i==index){
                    cubit.navigatorKeys[i].currentState?.popUntil((route) => route.isFirst);
                    return;
                  }
                  cubit.setTabIndex(i);

                },
              ),
            );
          },
        ),
      ),
    );
  }
}