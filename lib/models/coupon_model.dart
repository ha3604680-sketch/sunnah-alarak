import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/currency_utils.dart';

enum CouponType { percent, fixed }

class CouponModel {
  final String code;
  final CouponType type;
  final double value;
  final double minOrderAmount;
  final int maxUses;
  final int usedCount;
  final DateTime expiresAt;
  final bool isActive;

  const CouponModel({
    required this.code,
    required this.type,
    required this.value,
    this.minOrderAmount = 0,
    this.maxUses = 100,
    this.usedCount = 0,
    required this.expiresAt,
    this.isActive = true,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isExhausted => maxUses > 0 && usedCount >= maxUses;

  /// Validates coupon eligibility against [subtotalHalalas].
  /// Returns null if valid, or a localization error key if invalid.
  String? validate(int subtotalHalalas) {
    if (!isActive) return 'promo_invalid';
    if (isExpired) return 'promo_expired';
    if (isExhausted) return 'promo_exhausted';
    if (subtotalHalalas < CurrencyUtils.toHalalas(minOrderAmount)) {
      return 'promo_min_order';
    }
    return null;
  }

  /// Calculates discount in integer halalas, capped at subtotal.
  int calculateDiscountHalalas(int subtotalHalalas) {
    if (validate(subtotalHalalas) != null) return 0;
    final raw = type == CouponType.percent
        ? CurrencyUtils.percentOfHalalas(subtotalHalalas, value)
        : CurrencyUtils.toHalalas(value);
    return raw.clamp(0, subtotalHalalas);
  }

  Map<String, dynamic> toMap() => {
        'code': code.trim().toUpperCase(),
        'type': type == CouponType.percent ? 'percent' : 'fixed',
        'value': double.parse(value.toStringAsFixed(2)),
        'minOrderAmount': double.parse(minOrderAmount.toStringAsFixed(2)),
        'maxUses': maxUses,
        'usedCount': usedCount,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'isActive': isActive,
      };

  factory CouponModel.fromMap(String id, Map<String, dynamic> map) {
    final rawExp = map['expiresAt'];
    final expires = rawExp is Timestamp
        ? rawExp.toDate()
        : (rawExp is String
            ? (DateTime.tryParse(rawExp) ??
                DateTime.now().add(const Duration(days: 30)))
            : DateTime.now().add(const Duration(days: 30)));
    return CouponModel(
      code: (map['code'] ?? id).toString().toUpperCase(),
      type: (map['type'] ?? 'percent') == 'fixed'
          ? CouponType.fixed
          : CouponType.percent,
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      minOrderAmount: (map['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
      maxUses: (map['maxUses'] as num?)?.toInt() ?? 0,
      usedCount: (map['usedCount'] as num?)?.toInt() ?? 0,
      expiresAt: expires,
      isActive: map['isActive'] != false,
    );
  }
}
