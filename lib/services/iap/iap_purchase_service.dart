import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../helper/shared_preferences.dart';

/// Thrown when the store is unavailable or a purchase cannot be started.
class IapPurchaseException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const IapPurchaseException(this.message, {this.code, this.details});

  @override
  String toString() {
    if (code != null) return '[$code] $message';
    return message;
  }
}

/// Metadata for a store purchase awaiting backend verification.
class PendingIapPurchase {
  final String examId;
  final String productId;
  final String transactionId;
  final String verificationData;

  const PendingIapPurchase({
    required this.examId,
    required this.productId,
    required this.transactionId,
    required this.verificationData,
  });

  Map<String, dynamic> toJson() => {
    'examId': examId,
    'productId': productId,
    'transactionId': transactionId,
    'verificationData': verificationData,
  };

  factory PendingIapPurchase.fromJson(Map<String, dynamic> json) {
    return PendingIapPurchase(
      examId: (json['examId'] as String?) ?? '',
      productId: (json['productId'] as String?) ?? '',
      transactionId: (json['transactionId'] as String?) ?? '',
      verificationData: (json['verificationData'] as String?) ?? '',
    );
  }

  factory PendingIapPurchase.fromPurchase({
    required String examId,
    required PurchaseDetails purchase,
  }) {
    return PendingIapPurchase(
      examId: examId,
      productId: purchase.productID,
      transactionId: (purchase.purchaseID ?? '').trim(),
      verificationData: purchase.verificationData.serverVerificationData,
    );
  }
}

class _ActiveBuySession {
  final String productId;
  final String examId;
  final Set<String> transactionIdsBeforeBuy;
  final String? allowedRetryTransactionId;

  const _ActiveBuySession({
    required this.productId,
    required this.examId,
    required this.transactionIdsBeforeBuy,
    this.allowedRetryTransactionId,
  });
}

/// Wraps [InAppPurchase] store calls (query, buy, complete, restore).
class IapPurchaseService {
  IapPurchaseService._();

  static final IapPurchaseService instance = IapPurchaseService._();

  static const _pendingPurchaseKey = 'pending_iap_purchase';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, Completer<PurchaseDetails>> _pending = {};
  final Set<String> _seenTransactionIds = {};

  PurchaseDetails? _inMemoryPendingPurchase;
  _ActiveBuySession? _activeSession;
  String? _currentlyBuyingId;

  bool _initialized = false;

  static String get platform => Platform.isIOS ? 'ios' : 'android';

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _subscription ??= _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (Object error) =>
          debugPrint('[IapPurchaseService] stream error: $error'),
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _initialized = false;
  }

  Future<bool> isAvailable() => _iap.isAvailable();

  Future<ProductDetails?> queryProduct(String productId) async {
    final id = productId.trim();
    if (id.isEmpty) return null;

    final products = await queryProducts({id});
    return products[id];
  }

  /// Loads store [ProductDetails] for all [productIds] in one request.
  Future<Map<String, ProductDetails>> queryProducts(
    Set<String> productIds,
  ) async {
    final ids =
        productIds.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet();
    if (ids.isEmpty) return {};

    final bool available = await _iap.isAvailable();
    debugPrint('IAP AVAILABLE: $available');
    if (!available) return {};

    final response = await _iap.queryProductDetails(ids);
    if (response.error != null) {
      debugPrint(
        '[IapPurchaseService] query error: code=${response.error?.code}, message=${response.error?.message}',
      );
    }

    final products = response.productDetails;
    debugPrint('PRODUCTS FOUND: ${products.map((e) => e.id).toList()}');
    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('PRODUCTS NOT FOUND: ${response.notFoundIDs}');
    }

    return {for (final product in products) product.id: product};
  }

  Future<PendingIapPurchase?> loadPendingPurchase() async {
    final raw = await SharedPreference.getData(key: _pendingPurchaseKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final pending = PendingIapPurchase.fromJson(json);
      if (pending.examId.isEmpty || pending.transactionId.isEmpty) {
        return null;
      }
      return pending;
    } catch (e) {
      debugPrint('[IapPurchaseService] loadPendingPurchase parse error: $e');
      return null;
    }
  }

  Future<void> savePendingPurchase({
    required String examId,
    required PurchaseDetails purchase,
  }) async {
    final pending = PendingIapPurchase.fromPurchase(
      examId: examId,
      purchase: purchase,
    );
    _inMemoryPendingPurchase = purchase;
    await SharedPreference.setData(
      key: _pendingPurchaseKey,
      value: jsonEncode(pending.toJson()),
    );
  }

  Future<void> clearPendingPurchase() async {
    _inMemoryPendingPurchase = null;
    await SharedPreference.removeData(key: _pendingPurchaseKey);
  }

  /// Returns a pending purchase only when it belongs to [examId].
  Future<PendingIapPurchase?> pendingPurchaseForExam(String examId) async {
    final pending = await loadPendingPurchase();
    if (pending == null) return null;
    if (pending.examId.trim() != examId.trim()) return null;
    return pending;
  }

  /// Returns pending metadata for a different exam, if any.
  Future<PendingIapPurchase?> pendingPurchaseForOtherExam(String examId) async {
    final pending = await loadPendingPurchase();
    if (pending == null) return null;
    if (pending.examId.trim() == examId.trim()) return null;
    return pending;
  }

  /// Resolves [PurchaseDetails] for a saved pending purchase (in-memory or store queue).
  Future<PurchaseDetails> resolvePendingPurchaseDetails(
    PendingIapPurchase pending,
  ) async {
    if (_inMemoryPendingPurchase != null &&
        (_inMemoryPendingPurchase!.purchaseID ?? '').trim() ==
            pending.transactionId) {
      return _inMemoryPendingPurchase!;
    }

    final completer = Completer<PurchaseDetails>();
    _pending[pending.productId] = completer;
    _activeSession = _ActiveBuySession(
      productId: pending.productId,
      examId: pending.examId,
      transactionIdsBeforeBuy: Set.from(_seenTransactionIds),
      allowedRetryTransactionId: pending.transactionId,
    );

    try {
      await _iap.restorePurchases();
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw const IapPurchaseException(
            'Could not restore the pending purchase. Try again.',
          );
        },
      );
    } finally {
      _pending.remove(pending.productId);
      _activeSession = null;
    }
  }

  Future<PurchaseDetails> buyProduct(
    ProductDetails product, {
    required String examId,
    String? allowedRetryTransactionId,
  }) async {
    if (_currentlyBuyingId != null) {
      throw const IapPurchaseException('A purchase is already in progress');
    }

    _pending.remove(product.id);

    final completer = Completer<PurchaseDetails>();
    _pending[product.id] = completer;
    _activeSession = _ActiveBuySession(
      productId: product.id,
      examId: examId.trim(),
      transactionIdsBeforeBuy: Set.from(_seenTransactionIds),
      allowedRetryTransactionId: allowedRetryTransactionId,
    );
    _currentlyBuyingId = product.id;

    try {
      final param = PurchaseParam(productDetails: product);
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _pending.remove(product.id);
        throw const IapPurchaseException('Could not start purchase');
      }

      return await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          _pending.remove(product.id);
          throw const IapPurchaseException('Purchase timed out');
        },
      );
    } finally {
      _currentlyBuyingId = null;
      _activeSession = null;
    }
  }

  Future<void> finalizePurchase(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      await _iap.completePurchase(purchase);
    }
  }

  Future<void> restorePurchases() => _iap.restorePurchases();

  void _onPurchaseUpdate(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      _handlePurchase(purchase);
    }
  }

  bool _shouldAcceptPurchase(PurchaseDetails purchase) {
    final session = _activeSession;
    if (session == null) return false;

    final txId = (purchase.purchaseID ?? '').trim();
    if (txId.isEmpty) return true;

    final isKnownBeforeSession = session.transactionIdsBeforeBuy.contains(txId);
    if (!isKnownBeforeSession) return true;

    final allowedRetry = session.allowedRetryTransactionId?.trim();
    if (allowedRetry != null &&
        allowedRetry.isNotEmpty &&
        allowedRetry == txId &&
        session.examId.isNotEmpty) {
      debugPrint(
        '[IapPurchaseService] Accepting retry transaction $txId for exam ${session.examId}',
      );
      return true;
    }

    debugPrint(
      '[IapPurchaseService] Rejecting stale transaction $txId for product ${purchase.productID}',
    );
    return false;
  }

  void _handlePurchase(PurchaseDetails purchase) {
    final productId = purchase.productID;
    final completer = _pending[productId];
    final txId = (purchase.purchaseID ?? '').trim();

    if (txId.isNotEmpty) {
      _seenTransactionIds.add(txId);
    }

    debugPrint(
      '[IapPurchaseService] Handling purchase update: product=$productId, status=${purchase.status}, transactionId=$txId',
    );

    switch (purchase.status) {
      case PurchaseStatus.pending:
        debugPrint('[IapPurchaseService] Status is PENDING...');
        return;
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        if (completer != null && !completer.isCompleted) {
          if (!_shouldAcceptPurchase(purchase)) {
            return;
          }
          debugPrint(
            '[IapPurchaseService] Completing pending purchase for $productId',
          );
          completer.complete(purchase);
          _pending.remove(productId);
        } else {
          debugPrint(
            '[IapPurchaseService] Received purchase update with no active waiter. ID: $txId',
          );
        }
        return;
      case PurchaseStatus.error:
        final error = purchase.error;
        final message = error?.message ?? 'Purchase failed';
        final code = error?.code ?? 'unknown_error';
        final details = error?.details?.toString() ?? 'no_details';

        debugPrint(
          '[IapPurchaseService] Status is ERROR: code=$code, message=$message, details=$details',
        );

        if (completer != null && !completer.isCompleted) {
          completer.completeError(
            IapPurchaseException(
              'Store Error ($code): $message',
              code: code,
              details: details,
            ),
          );
          _pending.remove(productId);
        }
        return;
      case PurchaseStatus.canceled:
        debugPrint('[IapPurchaseService] Status is CANCELED.');
        if (completer != null && !completer.isCompleted) {
          completer.completeError(
            const IapPurchaseException('User canceled the purchase.'),
          );
          _pending.remove(productId);
        }
        return;
    }
  }
}
