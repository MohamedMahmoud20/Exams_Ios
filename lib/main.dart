import 'package:firebase_core/firebase_core.dart';
import 'package:bloc/bloc.dart';
import 'package:exam_flutter/utilities/observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_manager/local_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'init/screens/onboarding_splash.dart';
import 'services/helper/error_handler.dart';
import 'services/helper/shared_preferences.dart';
import 'services/iap/iap_purchase_service.dart';
import 'services/translations/translation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreference.init();
  await IapPurchaseService.instance.initialize();
  ErrorHandler.navigatorKey = mainNavigatorKey;
  Bloc.observer = MyBlocObserver();
  SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        systemNavigationBarColor: footerNavBarColor, systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent, statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark,
      )
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);

  final isArabic = await SharedPreference.getLocaleIsArabic();
  runApp(MyApp(initialLocale: isArabic ? const Locale('ar') : const Locale('en')));
}

final GlobalKey<NavigatorState> mainNavigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  final Locale initialLocale;

  const MyApp({super.key, required this.initialLocale});

  @override
  Widget build(BuildContext context) {

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return GetMaterialApp(
            navigatorKey: mainNavigatorKey,
            theme: ThemeData(scaffoldBackgroundColor: whiteColor),
            debugShowCheckedModeBanner: false,
            home: const OnboardingSplash(),
            translations: TranslationService(),
            locale: initialLocale,
            fallbackLocale: TranslationService.fallbackLocale,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                systemNavigationBarColor: footerNavBarColor, systemNavigationBarIconBrightness: Brightness.dark,
                systemNavigationBarDividerColor: Colors.transparent, statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark,
              ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(Get.locale!.languageCode == "ar" ? 1.05 : 1.0)),
                child: child!,
              ),
            ),
        );
      },
    );
  }
}