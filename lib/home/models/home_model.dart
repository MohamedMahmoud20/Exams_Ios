import '../../utilities/app_constants.dart';
import 'recent_result.dart';

/// One flat model for the home screen. Parse API once and use everywhere.
class HomeModel {
  final String userName;
  final int totalTests;
  final int takenTests;
  final bool discCompleted;
  final bool hollandCompleted;
  final bool herrmannCompleted;
  final List<RecentResult> recentResults;

  HomeModel({
    this.userName = '-----',
    this.totalTests = 3,
    this.takenTests = 0,
    this.discCompleted = false,
    this.hollandCompleted = false,
    this.herrmannCompleted = false,
    this.recentResults = const [],
  });

  /// Build from API /home data. Pass [isArabic] for names.
  factory HomeModel.fromJson(Map<String, dynamic> json, bool isArabic) {
    String userName = '-----';
    final user = json['user'] as Map<String, dynamic>?;
    if (user != null && user['name'] is Map) {
      final name = user['name'] as Map<String, dynamic>;
      userName = (isArabic ? name['ar'] : name['en'])?.toString() ?? name['en']?.toString() ?? '-----';
    }

    int totalTests = 3, takenTests = 0;
    final stats = json['stats'] as Map<String, dynamic>?;
    if (stats != null) {
      totalTests = _toInt(stats['totalTests'], 3);
      takenTests = _toInt(stats['takenTests'], 0);
    }

    bool disc = false, holland = false, herrmann = false;
    final sections = json['sections'] as Map<String, dynamic>?;
    final explore = sections?['exploreTests'] as List? ?? [];
    for (final t in explore) {
      if (t is! Map<String, dynamic>) continue;
      final nameMap = t['name'] is Map ? t['name'] as Map<String, dynamic> : null;
      final nameEn = nameMap?['en']?.toString().trim() ?? '';
      final nameAr = nameMap?['ar']?.toString().trim() ?? '';
      final name = '$nameEn $nameAr'.trim();
      final taken = t['isTaken'] == true;
      if (nameMatchesHerrmann(name)) herrmann = taken;
      else if (nameMatchesHolland(name)) holland = taken;
      else if (nameMatchesDisc(name)) disc = taken;
    }

    final recentList = <RecentResult>[];
    final recent = sections?['recentResults'] as List? ?? [];
    for (final r in recent) {
      if (r is! Map<String, dynamic>) continue;
      final resultId = (r['_id'] ?? r['id'])?.toString() ?? '';
      final exam = r['exam'] as Map<String, dynamic>?;
      final examNameMap = exam != null && exam['name'] is Map ? exam['name'] as Map<String, dynamic> : null;
      final testNameEn = examNameMap?['en']?.toString().trim() ?? '';
      final testNameAr = examNameMap?['ar']?.toString().trim() ?? '';
      final title = r['resultTitle'] as Map<String, dynamic>?;
      final tagEn = title?['en']?.toString().trim() ?? '';
      final tagAr = title?['ar']?.toString().trim() ?? '';
      final dateStr = r['date_made_on']?.toString() ?? '';
      recentList.add(RecentResult(
        id: resultId,
        testNameEn: testNameEn,
        testNameAr: testNameAr,
        tagEn: tagEn,
        tagAr: tagAr,
        tagColor: 'green',
        date: _formatDate(dateStr),
      ));
    }

    return HomeModel(
      userName: userName,
      totalTests: totalTests > 0 ? totalTests : 3,
      takenTests: takenTests,
      discCompleted: disc,
      hollandCompleted: holland,
      herrmannCompleted: herrmann,
      recentResults: recentList,
    );
  }

  static String _formatDate(String iso) {
    if (iso.isEmpty) return '';
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  static int _toInt(dynamic v, int fallback) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }
}
