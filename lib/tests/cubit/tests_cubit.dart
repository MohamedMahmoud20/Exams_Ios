import 'package:exam_flutter/common/toast_helper.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../utilities/app_constants.dart';
import '../../services/api_service/exams_api_service.dart';
import '../../services/api_service/iap_api_service.dart';
import '../../services/helper/error_handler.dart';
import '../../services/helper/shared_preferences.dart';
import '../../services/iap/iap_purchase_service.dart';
import '../models/exam_model.dart';
import '../models/exam_detail_model.dart';
import '../services/iap_product_resolver.dart';
import '../services/test_storage_service.dart';
import '../state/tests_state.dart';

class TestsCubit extends Cubit<TestsState> {
  TestsCubit() : super(TestsLoadingState());

  static TestsCubit get(BuildContext context) =>
      BlocProvider.of<TestsCubit>(context);

  final _examsApi = ExamsApiService();
  final _storage = TestStorageService();
  final _iapApi = IapApiService();
  final _iap = IapPurchaseService.instance;

  List<Exam> _exams = [];
  String? _activeExamId;
  List<String> _completedExamIds = [];
  List<String> _unlockedExamIds = [];
  Map<String, num> _appleTierPricesByProductId = {};
  Map<String, String> _storePriceLabelsByProductId = {};
  String _userEmail = '';
  ExamDetail? _lastExamDetail;
  String? _lastExamId;
  final Map<String, _ExamProgress> _examProgress = {};

  static final _defaultProgress = _ExamProgress(0, const {});

  List<Exam> get exams => _exams;
  String? get activeExamId => _activeExamId;
  List<String> get completedExamIds => _completedExamIds;
  List<String> get unlockedExamIds => _unlockedExamIds;

  /// Paid exam not yet purchased. Uses GET /exams `bought` field (`no` = locked).
  bool isLocked(Exam exam) => exam.isPaid && !exam.isBought;

  String priceLabelForExam(Exam exam) {
    if (exam.isFree) return 'tests_free'.tr;

    final productId = iapProductIdForExam(exam)?.trim();
    if (productId != null && productId.isNotEmpty) {
      final storePrice = _storePriceLabelsByProductId[productId];
      if (storePrice != null && storePrice.isNotEmpty) {
        return storePrice;
      }
    }

    final appleTierPrice =
        _appleTierPricesByProductId[exam.appleProductId.trim()];
    final price = appleTierPrice ?? exam.price;
    return 'SAR ${price.toStringAsFixed(0)}';
  }

  Future<void> load({String? preselectedType}) async {
    emit(TestsLoadingState());
    try {
      final token = await SharedPreference.getToken();
      final user = await SharedPreference.getUser();
      _userEmail = user?['email']?.toString() ?? '';
      final response = await _examsApi.getExams(token: token);
      _exams = response.data;
      await Future.wait([
        _loadAppleTierPrices(token: token),
        _loadStorePrices(),
      ]);
      _completedExamIds =
          _exams.where((e) => e.isTaken).map((e) => e.id).toList();
      _unlockedExamIds =
          _exams.where((e) => e.hasAccess).map((e) => e.id).toList();
      if (_exams.isNotEmpty && (preselectedType ?? '').trim().isNotEmpty) {
        try {
          final canonical = resolveTestTypeByName(preselectedType!);
          final exam = _exams.firstWhere(
            (e) =>
                resolveTestTypeByName('${e.name.en} ${e.name.ar}') == canonical,
          );
          _activeExamId = exam.id;
        } catch (_) {
          _activeExamId = _exams.first.id;
        }
      } else {
        _activeExamId = _exams.isEmpty ? null : _exams.first.id;
      }
      _emitLoaded();
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      if (!isClosed) emit(TestsErrorState(ErrorHandler.handleError(e)));
    }
  }

  Future<void> refresh() async => load();

  Future<void> _loadAppleTierPrices({String? token}) async {
    try {
      final response = await _examsApi.getAppleIapTiers(token: token);
      _appleTierPricesByProductId = {
        for (final tier in response.tiers)
          if (tier.appleProductId.trim().isNotEmpty)
            tier.appleProductId.trim(): tier.price,
      };
    } catch (e) {
      debugPrint('[TestsCubit] getAppleIapTiers error: $e');
      _appleTierPricesByProductId = {};
    }
  }

  /// Loads localized store prices (currency follows the user's App Store / Play region).
  Future<void> _loadStorePrices() async {
    final productIds = <String>{};
    for (final exam in _exams) {
      final productId = iapProductIdForExam(exam);
      if (productId != null && productId.isNotEmpty) {
        productIds.add(productId);
      }
    }
    if (productIds.isEmpty) {
      _storePriceLabelsByProductId = {};
      return;
    }

    try {
      if (!await _iap.isAvailable()) {
        _storePriceLabelsByProductId = {};
        return;
      }

      final products = await _iap.queryProducts(productIds);
      _storePriceLabelsByProductId = {
        for (final entry in products.entries)
          entry.key: entry.value.price,
      };
      debugPrint(
        '[TestsCubit] Store prices loaded: $_storePriceLabelsByProductId',
      );
    } catch (e) {
      debugPrint('[TestsCubit] _loadStorePrices error: $e');
      _storePriceLabelsByProductId = {};
    }
  }

  void _emitLoaded() {
    emit(
      TestsLoadedState(
        exams: _exams,
        activeExamId: _activeExamId,
        completedExamIds: _completedExamIds,
        unlockedExamIds: _unlockedExamIds,
      ),
    );
  }

  void setActiveExamId(String examId) {
    _activeExamId = examId;
    _emitLoaded();
  }

  void setActiveExamByType(String type) {
    try {
      final canonical = resolveTestTypeByName(type);
      final exam = _exams.firstWhere(
        (e) => resolveTestTypeByName('${e.name.en} ${e.name.ar}') == canonical,
      );
      setActiveExamId(exam.id);
    } catch (_) {}
  }

  void restoreListState() {
    if (_exams.isNotEmpty) _emitLoaded();
  }

  void openPayModal() {
    _emitLoaded();
  }

  /// Loads store product details for [exam] (price from App Store / Play Store).
  Future<ProductDetails?> loadIapProduct(Exam exam) async {
    try {
      final productId = iapProductIdForExam(exam);
      if (productId == null) return null;
      if (!await _iap.isAvailable()) return null;
      return await _iap.queryProduct(productId);
    } catch (e) {
      debugPrint('[TestsCubit] loadIapProduct error: $e');
      return null;
    }
  }

  Future<void> _ensureIapReady(Exam exam) async {
    final productId = iapProductIdForExam(exam);
    if (productId == null) {
      throw 'tests_iapUnavailable'.tr;
    }
    if (!await _iap.isAvailable()) {
      throw 'tests_iapUnavailable'.tr;
    }
  }

  /// Step 1: Opens the native store sheet (or reuses pending purchase for same exam).
  Future<PurchaseDetails> purchaseFromStore(Exam exam) async {
    final examId = exam.id.trim();
    if (examId.isEmpty) {
      throw 'tests_paymentError'.tr;
    }

    await _ensureIapReady(exam);

    final otherPending = await _iap.pendingPurchaseForOtherExam(examId);
    if (otherPending != null) {
      throw 'tests_pendingPurchaseOtherExam'.tr;
    }

    final sameExamPending = await _iap.pendingPurchaseForExam(examId);
    if (sameExamPending != null) {
      debugPrint(
        '[TestsCubit] Reusing pending store purchase for exam $examId',
      );
      return _iap.resolvePendingPurchaseDetails(sameExamPending);
    }

    final productId = iapProductIdForExam(exam)!;
    final product = await _iap.queryProduct(productId);
    if (product == null) {
      throw 'tests_iapProductNotFound'.tr;
    }

    try {
      final purchase = await _iap.buyProduct(
        product,
        examId: examId,
      );
      debugPrint('[TestsCubit] Store purchase completed.');
      debugPrint(
        '  ExamID: $examId, ProductID: $productId, TransactionID: ${purchase.purchaseID}',
      );

      await _iap.savePendingPurchase(examId: examId, purchase: purchase);
      return purchase;
    } on IapPurchaseException catch (e) {
      debugPrint('[TestsCubit] IAP Store Error: $e');
      rethrow;
    }
  }

  /// Step 2: Verifies with backend, finalizes store transaction, unlocks exam.
  Future<bool> verifyAndUnlockExam(Exam exam, PurchaseDetails purchase) async {
    final examId = exam.id.trim();
    if (examId.isEmpty) return false;

    final pending = await _iap.pendingPurchaseForExam(examId);
    if (pending != null &&
        (purchase.purchaseID ?? '').trim().isNotEmpty &&
        pending.transactionId != (purchase.purchaseID ?? '').trim()) {
      throw 'tests_pendingPurchaseMismatch'.tr;
    }

    debugPrint('[TestsCubit] Starting backend verification...');
    final verified = await _iapApi.verifyPurchase(
      examId: examId,
      purchase: purchase,
    );

    if (!verified.isCompleted) {
      final errorMsg = verified.message ?? 'Verification failed on server side';
      debugPrint('[TestsCubit] Verification failed: $errorMsg');
      throw errorMsg;
    }

    debugPrint(
      '[TestsCubit] Verification successful! Finalizing transaction with Apple/Google...',
    );
    await _iap.finalizePurchase(purchase);
    await _iap.clearPendingPurchase();
    await onPaymentCompleted(examId);
    return true;
  }

  /// Purchases [exam] via in-app purchase and verifies with the backend.
  Future<bool> purchaseExamWithIap(Exam exam) async {
    final purchase = await purchaseFromStore(exam);
    return verifyAndUnlockExam(exam, purchase);
  }

  /// Called after payment is confirmed: unlocks the exam and refreshes the list.
  Future<void> onPaymentCompleted(String examId) async {
    await _storage.unlockTest(examId);

    try {
      final token = await SharedPreference.getToken();
      final response = await _examsApi.getExams(token: token);
      _exams = response.data;
      await Future.wait([
        _loadAppleTierPrices(token: token),
        _loadStorePrices(),
      ]);
      _completedExamIds =
          _exams.where((e) => e.isTaken).map((e) => e.id).toList();
      _unlockedExamIds =
          _exams.where((e) => e.hasAccess).map((e) => e.id).toList();
    } catch (_) {
      // List refresh failed; user can pull to refresh — [isLocked] still follows API [bought].
    }

    if (!isClosed) {
      emit(
        TestsPaymentSuccessState(
          exams: _exams,
          activeExamId: _activeExamId,
          completedExamIds: _completedExamIds,
          unlockedExamIds: _unlockedExamIds,
        ),
      );
    }
  }

  Future<void> loadExamDetail(String examId) async {
    emit(TestDetailsState.loadingState);
    try {
      final token = await SharedPreference.getToken();
      final response = await _examsApi.getExamById(
        examId: examId,
        token: token,
      );
      _lastExamDetail = response.data;
      _lastExamId = examId;
      final memoryProgress = _examProgress[examId];
      final storedProgress =
          memoryProgress == null
              ? await _loadProgressFromStorage(examId)
              : null;
      final progress = memoryProgress ?? storedProgress ?? _defaultProgress;
      emit(
        TestDetailsState.loaded(
          response.data,
          progress.index,
          progress.answers,
        ),
      );
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      if (!isClosed) emit(TestDetailsState(error: ErrorHandler.handleError(e)));
    }
  }

  void saveExamProgress(
    String examId,
    int currentIndex,
    Map<int, int> answers,
  ) {
    _examProgress[examId] = _ExamProgress(
      currentIndex,
      Map<int, int>.from(answers),
    );
    _persistProgressToStorage(examId, currentIndex, answers);
    if (_lastExamId == examId && _lastExamDetail != null) {
      emit(TestDetailsState.loaded(_lastExamDetail!, currentIndex, answers));
    }
  }

  void clearExamProgress(String examId) {
    _examProgress.remove(examId);
    _clearProgressFromStorage(examId);
  }

  /// Returns my-result id on success (for GET /my-results/:id), or null on failure / missing id.
  Future<String?> submitExam(String examId) async {
    try {
      final detail = _lastExamId == examId ? _lastExamDetail : null;
      final totalQuestions =
          detail?.questions.length ?? detail?.questionCount ?? 0;
      if (totalQuestions <= 0) return null;

      final inMemory = _examProgress[examId];
      final progress = inMemory ?? await _loadProgressFromStorage(examId);
      if (progress == null) return null;

      final answersPayload = <int>[];
      for (int i = 0; i < totalQuestions; i++) {
        final answer = progress.answers[i];
        if (answer == null) return null;
        answersPayload.add(answer);
      }

      final token = await SharedPreference.getToken();
      final resultId = await _examsApi.solveExam(
        examId: examId,
        answers: answersPayload,
        token: token,
      );

      if (!_completedExamIds.contains(examId)) {
        _completedExamIds = [..._completedExamIds, examId];
      }
      clearExamProgress(examId);
      _emitLoaded();
      return resultId;
    } catch (e) {
      ErrorHandler.showNetworkErrorAlert(e);
      return null;
    }
  }

  Future<bool> hasCompleteAnswers(String examId) async {
    final detail = _lastExamId == examId ? _lastExamDetail : null;
    final totalQuestions =
        detail?.questions.length ?? detail?.questionCount ?? 0;
    if (totalQuestions <= 0) return false;
    final progress =
        _examProgress[examId] ?? await _loadProgressFromStorage(examId);
    if (progress == null) return false;
    for (int i = 0; i < totalQuestions; i++) {
      if (progress.answers[i] == null) return false;
    }
    return true;
  }

  Future<_ExamProgress?> _loadProgressFromStorage(String examId) async {
    final raw = await _storage.getExamProgress(examId);
    if (raw == null) return null;
    try {
      final index = raw['index'];
      final answersRaw = raw['answers'];
      if (index is! int || answersRaw is! Map<String, dynamic>) return null;
      final answers = <int, int>{};
      for (final entry in answersRaw.entries) {
        final key = int.tryParse(entry.key);
        final value = entry.value;
        if (key != null && value is int) {
          answers[key] = value;
        }
      }
      final progress = _ExamProgress(index, answers);
      _examProgress[examId] = progress;
      return progress;
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistProgressToStorage(
    String examId,
    int currentIndex,
    Map<int, int> answers,
  ) async {
    try {
      await _storage.saveExamProgress(
        examId: examId,
        currentIndex: currentIndex,
        answers: answers,
      );
    } catch (_) {}
  }

  Future<void> _clearProgressFromStorage(String examId) async {
    try {
      await _storage.clearExamProgress(examId);
    } catch (_) {}
  }
}

class _ExamProgress {
  final int index;
  final Map<int, int> answers;
  _ExamProgress(this.index, this.answers);
}
