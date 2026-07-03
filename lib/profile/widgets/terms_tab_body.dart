import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';

String _trApp(String key, String appName) {
  return key.tr.replaceAll('{{appName}}', appName);
}

class TermsTabBody extends StatelessWidget {
  final bool isScrollable;

  const TermsTabBody({super.key, this.isScrollable = true});

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    String appName = 'home_professionalStandards'.tr;

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TermsBanner(isRTL: isRTL),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _TermsSection(
                  isRTL: isRTL,
                  title: '${'terms_welcomeTitle'.tr} $appName',
                  body: '${_trApp('terms_p1', appName)}\n\n${_trApp('terms_p2', appName)}',
                ),
                _TermsSection(
                  isRTL: isRTL,
                  title: 'terms_licenseTitle'.tr,
                  body: _trApp('terms_p3', appName),
                ),
                _TermsSection(
                  isRTL: isRTL,
                  title: 'terms_privacyTitle'.tr,
                  body: 'terms_p4'.tr,
                ),
                _TermsSection(
                  isRTL: isRTL,
                  title: 'terms_testResultsTitle'.tr,
                  body: _trApp('terms_p5', appName),
                ),
                _TermsSectionWithBullets(
                  isRTL: isRTL,
                  title: 'terms_respTitle'.tr,
                  bullets: ['terms_resp1'.tr, 'terms_resp2'.tr, 'terms_resp3'.tr],
                ),
                _TermsSection(
                  isRTL: isRTL,
                  title: 'terms_modTitle'.tr,
                  body: 'terms_p6'.tr,
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          _TermsAgreementBox(isRTL: isRTL),
        ],
      ),
    );

    if (isScrollable) {
      return SingleChildScrollView(child: content);
    }
    return content;
  }
}

class _TermsBanner extends StatelessWidget {
  final bool isRTL;

  const _TermsBanner({required this.isRTL});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: mainColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: mainColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 10.h,
            right: isRTL ? null : -8,
            left: isRTL ? -8 : null,
            child: Icon(
              LucideIcons.fileText,
              size: 72.sp,
              color: whiteColor.withOpacity(0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                decoration: BoxDecoration(
                    color: whiteColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(15.r)),
                child: Text(
                  'termsLastUpdated'.tr,
                  style: resultTextStyle(
                      10.sp, whiteColor.withOpacity(0.9),
                      w: FontWeight.w600),
                  textAlign: isRTL ? TextAlign.right : TextAlign.left,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'more_terms'.tr,
                style: resultTextStyle(17.sp, whiteColor, w: FontWeight.w700),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
              SizedBox(height: 4.h),
              Text(
                'home_professionalStandards'.tr,
                style: resultTextStyle(11.sp, whiteColor.withOpacity(0.9)),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final bool isRTL;
  final String title;
  final String body;

  const _TermsSection({
    required this.isRTL,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: resultTextStyle(11.sp, foreground, w: FontWeight.w700),
          textAlign: isRTL ? TextAlign.right : TextAlign.left,
        ),
        SizedBox(height: 6.h),
        Text(
          body,
          style: resultTextStyle(12.sp, foreground, height: 1.45),
          textAlign: isRTL ? TextAlign.right : TextAlign.left,
        ),
        body == "terms_p6".tr
            ? const SizedBox()
            : Column(
                children: [
                  SizedBox(height: 10.h),
                  Divider(height: 0.8.h, color: borderColor, thickness: 1),
                ],
              ),
        SizedBox(height: 10.h),
      ],
    );
  }
}

class _TermsSectionWithBullets extends StatelessWidget {
  final bool isRTL;
  final String title;
  final List<String> bullets;

  const _TermsSectionWithBullets({
    required this.isRTL,
    required this.title,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: resultTextStyle(11.sp, foreground, w: FontWeight.w700),
          textAlign: isRTL ? TextAlign.right : TextAlign.left,
        ),
        SizedBox(height: 10.h),
        ...bullets.map((text) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Container(
                    margin: EdgeInsets.only(
                        top: 6.h, right: isRTL ? 0 : 10.w, left: isRTL ? 10.w : 0),
                    width: 6.w,
                    height: 6.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: mainColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: resultTextStyle(12.sp, foreground, height: 1.45),
                      textAlign: isRTL ? TextAlign.right : TextAlign.left,
                    ),
                  ),
                ],
              ),
            )),
        SizedBox(height: 5.h),
        Divider(height: 1.h, color: borderColor, thickness: 1),
        SizedBox(height: 10.h),
      ],
    );
  }
}

class _TermsAgreementBox extends StatelessWidget {
  final bool isRTL;

  const _TermsAgreementBox({required this.isRTL});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: primaryLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: mainColor.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: mainColor, width: 1),
              color: primaryLight,
            ),
            child: Icon(LucideIcons.check, size: 9.sp, color: mainColor),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'termsBanner'.tr,
              style: resultTextStyle(10.sp, mainColor, w: FontWeight.w600, height: 1.4),
              textAlign: isRTL ? TextAlign.right : TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
