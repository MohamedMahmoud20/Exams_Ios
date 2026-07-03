import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utilities/app_constants.dart';
import '../models/test_result_model.dart';

class TestStorageService {
  static final TestStorageService _instance = TestStorageService._();
  TestStorageService._();
  factory TestStorageService() => _instance;

  Future<List<TestResultModel>> getResults() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.results);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TestResultModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveResults(List<TestResultModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        StorageKeys.results, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<void> addResult(TestResultModel result) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getResults();
    existing.add(result);
    await prefs.setString(
        StorageKeys.results, jsonEncode(existing.map((e) => e.toJson()).toList()));
  }

  Future<List<String>> getUnlockedTests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.unlocked);
    if (raw == null || raw.isEmpty) return [testNameDisc];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final result = list.map((e) => e.toString()).toList();
      if (!result.contains(testNameDisc)) result.insert(0, testNameDisc);
      return result;
    } catch (_) {
      return [testNameDisc];
    }
  }

  Future<void> unlockTest(String testType) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getUnlockedTests();
    if (!current.contains(testType)) {
      current.add(testType);
      await prefs.setString(StorageKeys.unlocked, jsonEncode(current));
    }
  }

  Future<bool> isTestUnlocked(String testType) async {
    if (testType == testNameDisc) return true;
    final unlocked = await getUnlockedTests();
    return unlocked.contains(testType);
  }

  Future<Map<String, dynamic>> getAllExamProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.examProgress);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>?> getExamProgress(String examId) async {
    final all = await getAllExamProgress();
    final entry = all[examId];
    if (entry is Map<String, dynamic>) {
      return entry;
    }
    return null;
  }

  Future<void> saveExamProgress({
    required String examId,
    required int currentIndex,
    required Map<int, int> answers,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await getAllExamProgress();
    final encodedAnswers = answers.map((key, value) => MapEntry(key.toString(), value));
    all[examId] = {
      'index': currentIndex,
      'answers': encodedAnswers,
    };
    await prefs.setString(StorageKeys.examProgress, jsonEncode(all));
  }

  Future<void> clearExamProgress(String examId) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await getAllExamProgress();
    all.remove(examId);
    await prefs.setString(StorageKeys.examProgress, jsonEncode(all));
  }

  /// Clears all results (used by UI test scenario switcher).
  Future<void> clearResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(StorageKeys.results);
  }

  /// Resets unlocked tests to default (disc only).
  Future<void> resetUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.unlocked, jsonEncode([testNameDisc]));
  }
}
