import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../utilities/app_functions.dart';
import '../../auth/screens/login_screen.dart';
import '../cubit/init_cubit.dart';
import '../state/init_states.dart';
import '../widgets/onboarding_illustration.dart';
import '../widgets/onboarding_content.dart';
import '../widgets/onboarding_slide_data.dart';
import 'onboarding_splash.dart';

class OnboardingScreen extends StatefulWidget {
  final InitCubit cubit;
  const OnboardingScreen({super.key, required this.cubit});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  double _slideOpacity = 1.0;
  double _slideTranslateY = 0.0;
  List<double> _dotWidths = [28, 8, 8];

  void _animateToSlide(int newIndex, InitCubit cubit) {
    setState(() {
      _slideOpacity = 0.0;
      _slideTranslateY = 16;
    });

    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      cubit.goToSlide(newIndex);
      setState(() {
        _dotWidths = List.generate(3, (i) => i == newIndex ? 28.0 : 8.0,);
        _slideOpacity = 1.0;
        _slideTranslateY = 0;
      });
    });
  }

  void _handleNext(InitCubit cubit) {
    if (cubit.currentSlide < 2) {
      _animateToSlide(cubit.currentSlide + 1, cubit);
    } else {
      cubit.finishOnboarding();
    }
  }

  void _handleSkip(InitCubit cubit) {
    cubit.finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = localeIsRTL();

    return BlocProvider.value(
      value: widget.cubit,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: BlocConsumer<InitCubit, InitStates>(
          listener: (context, state) {
            if (state is OnboardingFinishedState) {
              widget.cubit.close();
              RoutesManager.navigatorAndRemoveToRoot(const LoginScreen());
            }
          },
          builder: (context, state) {
            final cubit = InitCubit.get(context);

            if (cubit.showSplash) {
              return const OnboardingSplash();
            }

            final slide = onboardingSlides[cubit.currentSlide];
            final topPadding = MediaQuery.of(context).padding.top;

            return Scaffold(
              backgroundColor: background,
              body: Padding(
                padding: EdgeInsets.only(top: topPadding),
                child: Column(
                  children: [
                    OnboardingIllustration(
                      slide: slide,
                      currentIndex: cubit.currentSlide,
                      slideOpacity: _slideOpacity,
                      onSkip: () => _handleSkip(cubit),
                      isLast: cubit.isLastSlide,
                    ),
                    OnboardingContent(
                      currentIndex: cubit.currentSlide,
                      slideOpacity: _slideOpacity,
                      slideTranslateY: _slideTranslateY,
                      dotWidths: _dotWidths,
                      onNext: () => _handleNext(cubit),
                      isLast: cubit.isLastSlide,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ));
  }
}

