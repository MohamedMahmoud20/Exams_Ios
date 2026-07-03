import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/screens/login_screen.dart';
import '../../home/parent_page.dart';
import '../../services/helper/shared_preferences.dart';
import '../screens/onboarding_screen.dart';
import '../state/init_states.dart';

class InitCubit extends Cubit<InitStates> {
  InitCubit() : super(InitInitialState());

  static InitCubit get(BuildContext context) => BlocProvider.of<InitCubit>(context);

  bool showSplash = true;
  int currentSlide = 0;

  void startSplashTimer() {
    showSplash = true;
    emit(SplashShowingState());

    Future.delayed(const Duration(seconds: 2), () async {
      if (isClosed) return;
      showSplash = false;

      final onboarded = await SharedPreference.isOnboarded();
      if (!onboarded) {
        if (!isClosed) emit(SplashNavigateState(OnboardingScreen(cubit : this)));
        return;
      }

      final token = await SharedPreference.getToken();
      if (token == null || token.isEmpty) {
        if (!isClosed) emit(SplashNavigateState(const LoginScreen()));
        return;
      }

      if (!isClosed) emit(SplashNavigateState(const ParentPage()));
    });
  }

  void nextSlide() {
    if (currentSlide < 2) {
      currentSlide++;
      emit(SlideChangedState(currentSlide));
    } else {
      finishOnboarding();
    }
  }

  void goToSlide(int index) {
    currentSlide = index;
    emit(SlideChangedState(currentSlide));
  }

  Future<void> finishOnboarding() async {
    await SharedPreference.setOnboarded();
    emit(OnboardingFinishedState());
  }

  bool get isLastSlide => currentSlide == 2;
}
