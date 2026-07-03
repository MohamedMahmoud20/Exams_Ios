import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../auth/screens/login_screen.dart';
import '../../home/parent_page.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import '../cubit/init_cubit.dart';
import '../state/init_states.dart';

class OnboardingSplash extends StatefulWidget {
  const OnboardingSplash({super.key});

  @override
  State<OnboardingSplash> createState() => _OnboardingSplashState();
}

class _OnboardingSplashState extends State<OnboardingSplash>
    with TickerProviderStateMixin {
  late final AnimationController _scaleOpacityController;
  late final AnimationController _bounceController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;
  late final Animation<double> _bounceAnim;
  late final InitCubit _initCubit;

  @override
  void initState() {
    super.initState();

    _scaleOpacityController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600),);
    _scaleAnim = CurvedAnimation(parent: _scaleOpacityController, curve: Curves.elasticOut,).drive(Tween<double>(begin: 0.4, end: 1.0));
    _opacityAnim = CurvedAnimation(parent: _scaleOpacityController, curve: Curves.easeIn,).drive(Tween<double>(begin: 0.0, end: 1.0));

    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200),);
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -14), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -14, end: 0), weight: 1),
    ]).animate(_bounceController);

    _scaleOpacityController.forward();
    _bounceController.repeat();

    _initCubit = InitCubit()..startSplashTimer();
  }

  @override
  void dispose() {
    _scaleOpacityController.dispose();
    _bounceController.dispose();
    // Do not close _initCubit here: keep it alive for OnboardingScreen. It is closed when navigating to Login or ParentPage, or when finishing onboarding.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = localeIsRTL();
    final size = MediaQuery.of(context).size;

    return BlocProvider.value(
      value: _initCubit,
      child: BlocListener<InitCubit, InitStates>(
        listener: (context, state) {
          if (state is SplashNavigateState) {
            final nextScreen = state.nextScreen;
            RoutesManager.navigatorAndRemoveToRoot(nextScreen);
            // Close cubit only when going to Login or Home, not when going to OnboardingScreen
            if (nextScreen is LoginScreen || nextScreen is ParentPage) {
              _initCubit.close();
            }
          }
        },
        child: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradientHero, begin: isArabic ? Alignment.topRight : Alignment.topLeft, end: isArabic ? Alignment.bottomLeft : Alignment.bottomRight,),
      ),
      child: Stack(
        children: [
          // Ring 1
          Positioned(
            top: size.height / 2 - 200,
            left: size.width / 2 - 182,
            child: Container(
              width: 340.w,
              height: 340.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: white10, width: 1),
              ),
            ),
          ),
          // Ring 2
          Positioned(
            top: size.height / 2 - 240,
            left: size.width / 2 - 220,
            child: Container(
              width: 410.w,
              height: 410.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: whiteColor.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([_scaleOpacityController, _bounceController]),
                  builder: (context, child) {
                    return Opacity(
                      opacity: _opacityAnim.value,
                      child: Transform.scale(
                        scale: _scaleAnim.value,
                        child: Transform.translate(
                          offset: Offset(0, _bounceAnim.value),
                          child: Container(
                            width: 96.w,
                            height: 96.w,
                            decoration: BoxDecoration(
                              color: white20,
                              borderRadius: BorderRadius.circular(28.r),
                              border: Border.all(color: white30, width: 1),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/splashes_logo.png',
                                width: 75.w,
                                height: 75.w,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: (AppSpacing.xl - 10).h),
                Text(
                  "app_name".tr,
                  textAlign: TextAlign.center,
                  style: SplashTitle.display5(context),
                ),
                SizedBox(height: (AppSpacing.sm - 4).h),
                Text(
                  "app_tagline".tr,
                  textAlign: TextAlign.center,
                  style: SplashTagline.display5(context),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
    );
  }
}
