import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../app_strings.dart';
import 'locale_service.dart';
import 'premium_service.dart';

class IapState {
  const IapState({
    required this.available,
    required this.loading,
    required this.products,
    required this.message,
  });

  final bool available;
  final bool loading;
  final List<ProductDetails> products;
  final String? message;

  IapState copyWith({
    bool? available,
    bool? loading,
    List<ProductDetails>? products,
    String? message,
  }) {
    return IapState(
      available: available ?? this.available,
      loading: loading ?? this.loading,
      products: products ?? this.products,
      message: message,
    );
  }
}

enum PurchaseCheck { valid, invalid, unavailable }

class PurchaseVerification {
  const PurchaseVerification(this.check, {this.expiresAt});

  final PurchaseCheck check;
  final DateTime? expiresAt;

  /// Interprets the `verifyPurchase` function response. "unavailable" means the
  /// server could not decide, so the purchase must be kept and checked again.
  factory PurchaseVerification.fromResponse(Object? data) {
    if (data is! Map) {
      return const PurchaseVerification(PurchaseCheck.unavailable);
    }
    if (data['valid'] == true) {
      final millis = int.tryParse('${data['expiryTimeMillis'] ?? ''}');
      return PurchaseVerification(
        PurchaseCheck.valid,
        expiresAt: millis == null || millis <= 0
            ? null
            : DateTime.fromMillisecondsSinceEpoch(millis),
      );
    }
    if (data['reason'] == 'api_error') {
      return const PurchaseVerification(PurchaseCheck.unavailable);
    }
    return const PurchaseVerification(PurchaseCheck.invalid);
  }
}

class IapService {
  IapService._();
  static final IapService instance = IapService._();

  static const Set<String> productIds = {'premium_monthly', 'premium_yearly'};

  InAppPurchase get _iap => InAppPurchase.instance;
  final PremiumService _premium = PremiumService.instance;

  final ValueNotifier<IapState> state = ValueNotifier<IapState>(
    const IapState(
      available: false,
      loading: true,
      products: [],
      message: null,
    ),
  );

  /// Bumped whenever a verified purchase changed the premium status.
  final ValueNotifier<int> premiumRevision = ValueNotifier<int>(0);

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Future<void>? _initFuture;
  // The launch-time subscription check must not show messages.
  bool _silentRestore = false;

  String _t(String key) =>
      AppLocalizations.lookup(LocaleService.instance.effectiveLanguageCode, key);

  /// Safe to call again: retries when the store or products were unavailable.
  Future<void> init() {
    return _initFuture ??= _init().whenComplete(() => _initFuture = null);
  }

  Future<void> _init() async {
    if (state.value.available && state.value.products.isNotEmpty) return;
    state.value = state.value.copyWith(loading: true);
    try {
      await _connect();
    } catch (error) {
      debugPrint('IAP: init failed: $error');
      state.value = state.value.copyWith(
        loading: false,
        message: _t('Store not available.'),
      );
    }
  }

  /// Picks up renewals and purchases that could not be verified earlier.
  Future<void> syncActiveSubscriptions() async {
    if (!state.value.available ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _silentRestore = true;
    try {
      await _iap.restorePurchases();
    } catch (error) {
      _silentRestore = false;
      debugPrint('IAP: subscription sync failed: $error');
    }
  }

  Future<void> _connect() async {
    final available = await _iap.isAvailable();
    state.value = state.value.copyWith(available: available, loading: true);

    if (!available) {
      state.value = state.value.copyWith(
        loading: false,
        message: _t('Store not available.'),
      );
      return;
    }

    // Listen first so that no purchase delivered at startup is missed.
    _subscription ??= _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) {
        state.value = state.value.copyWith(
          loading: false,
          message: _t('Purchase error.'),
        );
      },
    );

    await _queryProducts();
  }

  Future<void> _queryProducts() async {
    final response = await _iap.queryProductDetails(productIds);
    if (response.error != null) {
      state.value = state.value.copyWith(
        loading: false,
        message: _t('Unable to load products.'),
      );
      return;
    }

    final products = response.productDetails.toList()
      ..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));

    state.value = state.value.copyWith(
      loading: false,
      products: products,
      message: products.isEmpty ? _t('No products found.') : null,
    );
  }

  Future<void> buy(ProductDetails product) async {
    try {
      final param = PurchaseParam(productDetails: product);
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) _showMessage('Purchase failed.');
    } catch (error) {
      debugPrint('IAP: buy failed: $error');
      _showMessage('Purchase failed.');
    }
  }

  Future<void> restore() async {
    _silentRestore = false;
    try {
      await _iap.restorePurchases();
    } catch (error) {
      debugPrint('IAP: restore failed: $error');
      _showMessage('Could not restore purchases. Please try again.');
    }
  }

  void _showMessage(String key) {
    state.value = state.value.copyWith(message: _t(key));
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    final isRestore = purchases.every(
      (purchase) => purchase.status == PurchaseStatus.restored,
    );
    final silent = _silentRestore && isRestore;
    if (isRestore) _silentRestore = false;
    if (purchases.isEmpty) {
      if (!silent) _showMessage('No purchases to restore.');
      return;
    }

    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.pending) {
        _showMessage('Purchase pending...');
        continue;
      }

      if (purchase.status == PurchaseStatus.error ||
          purchase.status == PurchaseStatus.canceled) {
        if (purchase.status == PurchaseStatus.error) {
          _showMessage('Purchase failed.');
        } else {
          state.value = state.value.copyWith(message: null);
        }
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        continue;
      }

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        final result = await _verifyPurchase(purchase);
        if (result.check != PurchaseCheck.valid) {
          // Do not acknowledge it: an unverified purchase is checked again on
          // the next launch, and Google refunds it if it is never accepted.
          if (!silent) {
            _showMessage(
              result.check == PurchaseCheck.unavailable
                  ? 'We could not verify your purchase yet. It will be checked again automatically.'
                  : 'Purchase invalid.',
            );
          }
          continue;
        }
        await _premium.grantSubscriptionUntil(
          result.expiresAt ?? _fallbackExpiry(purchase.productID),
        );
        premiumRevision.value++;
        if (!silent) _showMessage('Premium active.');
        if (purchase.pendingCompletePurchase) {
          try {
            await _iap.completePurchase(purchase);
          } catch (error) {
            // Still pending, so the next launch acknowledges it.
            debugPrint('IAP: completePurchase failed: $error');
          }
        }
      }
    }
  }

  Future<PurchaseVerification> _verifyPurchase(
    PurchaseDetails purchase,
  ) async {
    if (kDebugMode) return const PurchaseVerification(PurchaseCheck.valid);
    try {
      final token = purchase.verificationData.serverVerificationData;
      if (token.isEmpty) {
        return const PurchaseVerification(PurchaseCheck.invalid);
      }
      final callable =
          FirebaseFunctions.instance.httpsCallable('verifyPurchase');
      final response = await callable.call(<String, dynamic>{
        // Still required by server versions deployed before the package check.
        'packageName': 'com.mrahmiakpinar.sparkio',
        'productId': purchase.productID,
        'purchaseToken': token,
      });
      return PurchaseVerification.fromResponse(response.data);
    } catch (error) {
      debugPrint('IAP: verification failed: $error');
      return const PurchaseVerification(PurchaseCheck.unavailable);
    }
  }

  DateTime _fallbackExpiry(String productId) => DateTime.now().add(
    Duration(days: productId == 'premium_yearly' ? 365 : 30),
  );
}
