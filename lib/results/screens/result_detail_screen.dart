import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_file/open_file.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../app_manager/local_data.dart';
import '../../app_manager/routes_manager.dart';
import '../../common/main_header.dart';
import '../../common/toast_helper.dart';
import '../../services/api_service/results_api_service.dart';
import '../../services/helper/shared_preferences.dart';
import '../../utilities/app_functions.dart';
import '../../utilities/text_style.dart';
import '../cubit/result_detail_cubit.dart';
import '../models/my_result_detail.dart';
import '../skeleton/result_detail_screen_skeleton.dart';
import '../state/result_detail_state.dart';
import '../widgets/hero_card.dart';
import '../widgets/result_detail_widgets.dart';
import '../widgets/results_widgets.dart';

class ResultDetailScreen extends StatefulWidget {
  final String resultId;

  const ResultDetailScreen({super.key, required this.resultId});

  @override
  State<ResultDetailScreen> createState() => _ResultDetailScreenState();
}

class _ResultDetailScreenState extends State<ResultDetailScreen> {
  late final ResultDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = ResultDetailCubit()..load(widget.resultId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _downloadPdf() async {
    final token = await SharedPreference.getToken();
    if (token == null || token.isEmpty) {
      showToast('result_notAuthenticated'.tr, isError: true);
      return;
    }
    final api = ResultsApiService();
    api.downloadResultPdf(
      resultId: widget.resultId,
      token: token,
      onSuccess: (filePath) {
        showToast('result_downloadSuccess'.tr, isError: false);
        OpenFile.open(filePath);
      },
      onError: (message) => showToast(message.startsWith('result_') ? message.tr : message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = localeIsRTL();
    final lang = isRTL ? 'ar' : 'en';

    return BlocProvider.value(
      value: _cubit,
      child:  BlocBuilder<ResultDetailCubit, ResultDetailState>(
          builder: (context, state) {
            if (state is ResultDetailLoadingState || state is ResultDetailInitialState) {
              return Scaffold(
                backgroundColor: background,
                body: Column(
                    children: [
                      MainHeader(
                        title: 'result_loading'.tr,
                        subtitle: '',
                        icon: LucideIcons.chartColumn,
                        gradient: gradientHero,
                        showBack: true,
                        onBack: () => RoutesManager.pop(context),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 14.h),
                          child: Skeletonizer(
                            enabled: true,
                            child: const ResultDetailScreenSkeleton(),
                          ),
                        ),
                      ),
                    ],
                ),
                bottomNavigationBar: Container(
                  padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
                  decoration: BoxDecoration(
                    color: background,
                    border: Border(top: BorderSide(color: borderColor, width: 0.5)),
                  ),
                  child: Container(
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: skeletonGreyLight,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ),
              );
            }
            if (state is ResultDetailErrorState) {
              final msg = state.message.startsWith('result_') ? state.message.tr : state.message;
              return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(msg, textAlign: TextAlign.center, style: resultTextStyle(12.sp, mutedForeground)),
                  ),
              );
            }
            if (state is! ResultDetailLoadedState) return const SizedBox.shrink();

            final d = state.detail;
            final meta = getResultTestMeta(d.testType);
            final formattedDate = formatResultDate(d.date, lang);
            final typeLabel = d.typeLabel(lang);
            final description = d.description(lang);
            final fields = d.fields.map((f) => f.get(lang)).toList();
            final careers = d.careers.map((c) => c.get(lang)).toList();
            final strengths = d.strengths.map((s) => s.get(lang)).toList();
            final weaknesses = d.weaknesses.map((w) => w.get(lang)).toList();
            final developmentTips = d.developmentTips.map((t) => t.get(lang)).toList();

            return Scaffold(
              backgroundColor: background,
              body: Column(
                children: [
                  MainHeader(
                    title: typeLabel,
                      subtitle: formattedDate,
                      icon: meta.icon,
                      gradient: meta.gradient,
                      showBack: true,
                      onBack: () => RoutesManager.pop(context),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 14.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HeroCard(detail: d, meta: meta, typeLabel: typeLabel, description: description, formattedDate: formattedDate, isRTL: isRTL),
                            SizedBox(height: 12.h),
                            resultSectionCard(
                              isRTL: isRTL,
                              headerRow: resultCardHeader(meta.gradient, LucideIcons.bookOpen, 'result_explanation'.tr.toUpperCase(), whiteColor, isRTL: isRTL),
                              body: Text(description, style: resultTextStyle(12.sp, mutedForeground, height: 21 / 14), textAlign: isRTL ? TextAlign.right : TextAlign.left),
                            ),
                            if (strengths.isNotEmpty) ...[
                              SizedBox(height: 12.h),
                              resultSectionCard(
                                isRTL: isRTL,
                                headerRow: resultCardHeader(meta.gradient, LucideIcons.zap, 'result_strengths'.tr.toUpperCase(), whiteColor, isRTL: isRTL),
                                body: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                                  children: strengths.map((s) => resultChip(s, isRTL: isRTL)).toList(),
                                ),
                              ),
                            ],
                            if (weaknesses.isNotEmpty) ...[
                              SizedBox(height: 12.h),
                              resultSectionCard(
                                isRTL: isRTL,
                                headerRow: resultCardHeader([secondary], LucideIcons.circleAlert, 'result_weaknesses'.tr.toUpperCase(), mutedForeground, isRTL: isRTL),
                                body: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                                  children: weaknesses.map((w) => resultChip(w, isRTL: isRTL)).toList(),
                                ),
                              ),
                            ],
                            SizedBox(height: 12.h),
                            resultSectionCard(
                              isRTL: isRTL,
                              headerRow: resultCardHeader([primaryLight], LucideIcons.graduationCap, 'result_suggestedFields'.tr.toUpperCase(), mainColor, isRTL: isRTL),
                              body: Wrap(
                                spacing: 6.w,
                                runSpacing: 6.h,
                                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                                children: fields.map((f) => resultChip(f, isRTL: isRTL)).toList(),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            resultSectionCard(
                              isRTL: isRTL,
                              headerRow: resultCardHeader([secondary], LucideIcons.briefcase, 'result_suggestedCareers'.tr.toUpperCase(), mutedForeground, isRTL: isRTL),
                                body: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                                  children: careers.map((c) => resultCareerChip(c, isRTL: isRTL)).toList(),
                                ),
                            ),
                            if (developmentTips.isNotEmpty) ...[
                              SizedBox(height: 12.h),
                              resultSectionCard(
                                isRTL: isRTL,
                                headerRow: resultCardHeader([primaryLight], LucideIcons.trendingUp, 'result_developmentTips'.tr, mainColor, isRTL: isRTL),
                                body: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                                  children: developmentTips.map((t) => resultChip(t, isRTL: isRTL)).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              bottomNavigationBar: DownloadPdfCta(meta: meta, isRTL: isRTL, onTap: _downloadPdf),
            );
          },
        ),
    );
  }
}
