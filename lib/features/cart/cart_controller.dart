import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/cart_item_model.dart';
import '../../models/coupon_model.dart';
import '../../models/product_model.dart';
import '../../models/store_settings_model.dart';
import '../../services/firestore_service.dart';
import '../../core/providers/app_providers.dart';

class CartSummary {
  final int subtotalHalalas;
  final int discountHalalas;
  final int deliveryFeeHalalas;
  final int codFeeHalalas;
  final int vatHalalas;
  final int totalHalalas;
  final int freeDeliveryRemainingHalalas;
  final bool isFreeDelivery;
  final double freeDeliveryProgress; // 0.0 to 1.0

  const CartSummary({
    required this.subtotalHalalas,
    required this.discountHalalas,
    required this.deliveryFeeHalalas,
    required this.codFeeHalalas,
    required this.vatHalalas,
    required this.totalHalalas,
    required this.freeDeliveryRemainingHalalas,
    required this.isFreeDelivery,
    required this.freeDeliveryProgress,
  });

  double get subtotal => CurrencyUtils.fromHalalas(subtotalHalalas);
  double get discount => CurrencyUtils.fromHalalas(discountHalalas);
  double get deliveryFee => CurrencyUtils.fromHalalas(deliveryFeeHalalas);
  double get codFee => CurrencyUtils.fromHalalas(codFeeHalalas);
  double get vatAmount => CurrencyUtils.fromHalalas(vatHalalas);
  double get total => CurrencyUtils.fromHalalas(totalHalalas);
  double get freeDeliveryRemaining =>
      CurrencyUtils.fromHalalas(freeDeliveryRemainingHalalas);
}

class CartState {
  final List<CartItemModel> items;
  final CouponModel? appliedCoupon;
  final String? promoErrorKey;

  const CartState({
    this.items = const [],
    this.appliedCoupon,
    this.promoErrorKey,
  });

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get subtotalHalalas =>
      items.fold<int>(0, (sum, item) => sum + item.lineTotalHalalas);

  CartState copyWith({
    List<CartItemModel>? items,
    CouponModel? appliedCoupon,
    bool clearCoupon = false,
    String? promoErrorKey,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      promoErrorKey: clearError ? null : (promoErrorKey ?? this.promoErrorKey),
    );
  }

  /// Calculates financial breakdown strictly in integer halalas to eliminate
  /// floating-point errors. Supports both VAT-inclusive and VAT-exclusive modes.
  CartSummary calculateSummary({
    required StoreSettingsModel settings,
    required double zoneDeliveryFee,
    required bool isCod,
  }) {
    final sub = subtotalHalalas;
    final discount = appliedCoupon?.calculateDiscountHalalas(sub) ?? 0;
    final afterDiscount = (sub - discount).clamp(0, sub);

    final thresholdHalalas =
        CurrencyUtils.toHalalas(settings.freeDeliveryThreshold);
    final isFreeDelivery =
        sub > 0 && thresholdHalalas > 0 && afterDiscount >= thresholdHalalas;
    final remaining = (thresholdHalalas - afterDiscount).clamp(0, thresholdHalalas);
    final progress = thresholdHalalas <= 0
        ? 1.0
        : (afterDiscount / thresholdHalalas).clamp(0.0, 1.0);

    final deliveryHalalas = sub == 0
        ? 0
        : (isFreeDelivery ? 0 : CurrencyUtils.toHalalas(zoneDeliveryFee));

    final codHalalas = (sub > 0 && isCod && settings.codEnabled)
        ? CurrencyUtils.toHalalas(settings.codFee)
        : 0;

    final taxableHalalas = afterDiscount + deliveryHalalas + codHalalas;
    final vatHalalas = CurrencyUtils.calculateVatHalalas(
      taxableHalalas: taxableHalalas,
      vatRatePercent: settings.vatRate,
      pricesIncludeVat: settings.pricesIncludeVat,
    );

    final totalHalalas =
        settings.pricesIncludeVat ? taxableHalalas : taxableHalalas + vatHalalas;

    return CartSummary(
      subtotalHalalas: sub,
      discountHalalas: discount,
      deliveryFeeHalalas: deliveryHalalas,
      codFeeHalalas: codHalalas,
      vatHalalas: vatHalalas,
      totalHalalas: totalHalalas,
      freeDeliveryRemainingHalalas: remaining,
      isFreeDelivery: isFreeDelivery,
      freeDeliveryProgress: progress,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final FirestoreService _firestore;

  CartNotifier(this._firestore) : super(const CartState());

  /// Adds product while strictly enforcing available stock limits.
  bool addProduct(ProductModel product, {int qty = 1}) {
    if (product.isOutOfStock || qty <= 0) return false;
    final current = List<CartItemModel>.from(state.items);
    final idx = current.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      final newQty = current[idx].quantity + qty;
      if (newQty > product.stock) {
        current[idx] = current[idx].copyWith(quantity: product.stock);
        state = state.copyWith(items: current, clearError: true);
        return false;
      }
      current[idx] = current[idx].copyWith(quantity: newQty, product: product);
    } else {
      current.add(
        CartItemModel(
          product: product,
          quantity: qty.clamp(1, product.stock),
        ),
      );
    }
    state = state.copyWith(items: current, clearError: true);
    return true;
  }

  void updateQuantity(String productId, int quantity) {
    final current = List<CartItemModel>.from(state.items);
    final idx = current.indexWhere((e) => e.product.id == productId);
    if (idx < 0) return;

    if (quantity <= 0) {
      current.removeAt(idx);
    } else {
      final maxStock = current[idx].product.stock;
      current[idx] = current[idx].copyWith(
        quantity: quantity.clamp(1, maxStock),
      );
    }

    // Re-validate applied coupon against updated subtotal
    CouponModel? coupon = state.appliedCoupon;
    String? errorKey;
    final newSub = current.fold<int>(0, (s, i) => s + i.lineTotalHalalas);
    if (coupon != null && coupon.validate(newSub) != null) {
      errorKey = coupon.validate(newSub);
      coupon = null;
    }

    state = CartState(
      items: current,
      appliedCoupon: coupon,
      promoErrorKey: errorKey,
    );
  }

  void removeItem(String productId) => updateQuantity(productId, 0);

  void clear() {
    state = const CartState();
  }

  /// Applies a single coupon after validating activation, expiry, max uses,
  /// and minimum order requirement. Prevents stacking multiple coupons.
  Future<String?> applyCoupon(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return 'promo_invalid';

    if (state.appliedCoupon != null) {
      if (state.appliedCoupon!.code == trimmed) {
        return null;
      }
      state = state.copyWith(promoErrorKey: 'promo_single_only');
      return 'promo_single_only';
    }

    final coupon = await _firestore.getCouponByCode(trimmed);
    if (coupon == null) {
      state = state.copyWith(promoErrorKey: 'promo_invalid');
      return 'promo_invalid';
    }

    final errorKey = coupon.validate(state.subtotalHalalas);
    if (errorKey != null) {
      state = state.copyWith(promoErrorKey: errorKey);
      return errorKey;
    }

    state = state.copyWith(appliedCoupon: coupon, clearError: true);
    return null;
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true, clearError: true);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>(
  (ref) => CartNotifier(ref.read(firestoreServiceProvider)),
);
