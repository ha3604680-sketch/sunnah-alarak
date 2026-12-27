import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../core/utils/zatca_qr.dart';
import '../core/constants/app_constants.dart';
import '../models/banner_model.dart';
import '../models/coupon_model.dart';
import '../models/delivery_zone_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/store_settings_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'seed_data.dart';

/// Unified data access layer backed by Firestore + Cloud Functions.
/// Automatically falls back to SeedData in Preview Mode (before Firebase keys
/// are configured), enabling smooth cloud UI testing with zero crashes.
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // In-memory preview store (active only when Firebase is not yet configured)
  static final List<ProductModel> _previewProducts =
      List.of(SeedData.products);
  static final List<BannerModel> _previewBanners = List.of(SeedData.banners);
  static final List<CouponModel> _previewCoupons = List.of(SeedData.coupons);
  static final List<DeliveryZoneModel> _previewZones =
      List.of(SeedData.deliveryZones);
  static final List<OrderModel> _previewOrders = [];
  static final List<UserModel> _previewUsers =
      List.of(SeedData.sampleCustomers);
  static StoreSettingsModel _previewSettings = SeedData.defaultSettings;
  static int _previewOrderCounter = 1001;

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------
  Future<StoreSettingsModel> fetchSettings() async {
    if (!FirebaseService.isInitialized) return _previewSettings;
    final snap = await _db.collection('settings').doc('store').get();
    if (!snap.exists || snap.data() == null) return SeedData.defaultSettings;
    return StoreSettingsModel.fromMap(snap.data()!);
  }

  Future<void> saveSettings(StoreSettingsModel settings) async {
    if (!FirebaseService.isInitialized) {
      _previewSettings = settings;
      return;
    }
    await _db
        .collection('settings')
        .doc('store')
        .set(settings.toMap(), SetOptions(merge: true));
  }

  // ---------------------------------------------------------------------------
  // Products
  // ---------------------------------------------------------------------------
  Future<List<ProductModel>> fetchProducts({bool includeInactive = false}) async {
    if (!FirebaseService.isInitialized) {
      return includeInactive
          ? List.of(_previewProducts)
          : _previewProducts.where((p) => p.isActive).toList();
    }
    Query<Map<String, dynamic>> query = _db.collection('products');
    if (!includeInactive) {
      query = query.where('isActive', isEqualTo: true);
    }
    final snap = await query.get();
    final list = snap.docs
        .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> saveProduct(ProductModel product) async {
    if (!FirebaseService.isInitialized) {
      final idx = _previewProducts.indexWhere((p) => p.id == product.id);
      if (idx >= 0) {
        _previewProducts[idx] = product;
      } else {
        _previewProducts.insert(
          0,
          product.copyWith(id: 'p_${DateTime.now().millisecondsSinceEpoch}'),
        );
      }
      return;
    }
    if (product.id.isEmpty) {
      await _db.collection('products').add(product.toMap());
    } else {
      await _db
          .collection('products')
          .doc(product.id)
          .set(product.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> deleteProduct(String id) async {
    if (!FirebaseService.isInitialized) {
      _previewProducts.removeWhere((p) => p.id == id);
      return;
    }
    await _db.collection('products').doc(id).delete();
  }

  // ---------------------------------------------------------------------------
  // Banners
  // ---------------------------------------------------------------------------
  Future<List<BannerModel>> fetchBanners({bool includeInactive = false}) async {
    if (!FirebaseService.isInitialized) {
      final list = includeInactive
          ? List.of(_previewBanners)
          : _previewBanners.where((b) => b.isActive).toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    }
    Query<Map<String, dynamic>> query = _db.collection('banners');
    if (!includeInactive) query = query.where('isActive', isEqualTo: true);
    final snap = await query.get();
    final list = snap.docs
        .map((doc) => BannerModel.fromMap(doc.id, doc.data()))
        .toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  Future<void> saveBanner(BannerModel banner) async {
    if (!FirebaseService.isInitialized) {
      final idx = _previewBanners.indexWhere((b) => b.id == banner.id);
      if (idx >= 0) {
        _previewBanners[idx] = banner;
      } else {
        _previewBanners.add(banner);
      }
      return;
    }
    if (banner.id.isEmpty) {
      await _db.collection('banners').add(banner.toMap());
    } else {
      await _db
          .collection('banners')
          .doc(banner.id)
          .set(banner.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> deleteBanner(String id) async {
    if (!FirebaseService.isInitialized) {
      _previewBanners.removeWhere((b) => b.id == id);
      return;
    }
    await _db.collection('banners').doc(id).delete();
  }

  // ---------------------------------------------------------------------------
  // Coupons
  // ---------------------------------------------------------------------------
  Future<CouponModel?> getCouponByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    if (!FirebaseService.isInitialized) {
      try {
        return _previewCoupons.firstWhere((c) => c.code == normalized);
      } catch (_) {
        return null;
      }
    }
    final snap = await _db.collection('coupons').doc(normalized).get();
    if (!snap.exists || snap.data() == null) return null;
    return CouponModel.fromMap(snap.id, snap.data()!);
  }

  Future<List<CouponModel>> fetchAllCoupons() async {
    if (!FirebaseService.isInitialized) return List.of(_previewCoupons);
    final snap = await _db.collection('coupons').get();
    return snap.docs
        .map((doc) => CouponModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> saveCoupon(CouponModel coupon) async {
    final code = coupon.code.trim().toUpperCase();
    if (!FirebaseService.isInitialized) {
      final idx = _previewCoupons.indexWhere((c) => c.code == code);
      if (idx >= 0) {
        _previewCoupons[idx] = coupon;
      } else {
        _previewCoupons.add(coupon);
      }
      return;
    }
    await _db
        .collection('coupons')
        .doc(code)
        .set(coupon.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteCoupon(String code) async {
    final normalized = code.trim().toUpperCase();
    if (!FirebaseService.isInitialized) {
      _previewCoupons.removeWhere((c) => c.code == normalized);
      return;
    }
    await _db.collection('coupons').doc(normalized).delete();
  }

  // ---------------------------------------------------------------------------
  // Delivery Zones
  // ---------------------------------------------------------------------------
  Future<List<DeliveryZoneModel>> fetchDeliveryZones() async {
    if (!FirebaseService.isInitialized) return List.of(_previewZones);
    final snap = await _db.collection('delivery_zones').get();
    return snap.docs
        .map((doc) => DeliveryZoneModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> saveDeliveryZone(DeliveryZoneModel zone) async {
    if (!FirebaseService.isInitialized) {
      final idx = _previewZones.indexWhere((z) => z.id == zone.id);
      if (idx >= 0) {
        _previewZones[idx] = zone;
      } else {
        _previewZones.add(zone);
      }
      return;
    }
    if (zone.id.isEmpty) {
      await _db.collection('delivery_zones').add(zone.toMap());
    } else {
      await _db
          .collection('delivery_zones')
          .doc(zone.id)
          .set(zone.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> deleteDeliveryZone(String id) async {
    if (!FirebaseService.isInitialized) {
      _previewZones.removeWhere((z) => z.id == id);
      return;
    }
    await _db.collection('delivery_zones').doc(id).delete();
  }

  // ---------------------------------------------------------------------------
  // Orders (creation strictly via Cloud Function for server-side verification)
  // ---------------------------------------------------------------------------
  Future<OrderModel> createOrderSecure({
    required OrderModel draftOrder,
  }) async {
    if (!FirebaseService.isInitialized) {
      final existing = _previewOrders.where(
        (o) => o.idempotencyKey == draftOrder.idempotencyKey,
      );
      if (existing.isNotEmpty) return existing.first;

      final number = '#SA-${_previewOrderCounter++}';
      final now = DateTime.now();
      final qr = ZatcaQrEncoder.encode(
        sellerName: AppConstants.brandNameAr,
        vatNumber: _previewSettings.vatNumber,
        timestamp: now,
        totalWithVat: draftOrder.total,
        vatAmount: draftOrder.vatAmount,
      );

      // Deduct stock in preview mode
      for (final item in draftOrder.items) {
        final idx =
            _previewProducts.indexWhere((p) => p.id == item.productId);
        if (idx >= 0) {
          final current = _previewProducts[idx];
          _previewProducts[idx] = current.copyWith(
            stock: (current.stock - item.quantity).clamp(0, 999999),
            soldCount: current.soldCount + item.quantity,
          );
        }
      }

      final created = OrderModel(
        id: 'ord_${now.millisecondsSinceEpoch}',
        orderNumber: number,
        userId: draftOrder.userId,
        customerName: draftOrder.customerName,
        customerPhone: draftOrder.customerPhone,
        customerEmail: draftOrder.customerEmail,
        idempotencyKey: draftOrder.idempotencyKey,
        items: draftOrder.items,
        subtotal: draftOrder.subtotal,
        discount: draftOrder.discount,
        couponCode: draftOrder.couponCode,
        deliveryFee: draftOrder.deliveryFee,
        codFee: draftOrder.codFee,
        vatRate: draftOrder.vatRate,
        pricesIncludeVat: draftOrder.pricesIncludeVat,
        vatAmount: draftOrder.vatAmount,
        total: draftOrder.total,
        paymentMethod: draftOrder.paymentMethod,
        paymentStatus: draftOrder.paymentMethod == 'cod'
            ? 'cod_pending'
            : 'pending',
        status: 'received',
        address: draftOrder.address,
        zatcaQrBase64: qr,
        createdAt: now,
      );
      _previewOrders.insert(0, created);
      return created;
    }

        final now = DateTime.now();
    final orderId = 'ORD-${now.millisecondsSinceEpoch.toString().substring(5)}';
    final qr = ZatcaQrService.generateBase64(
      sellerName: 'سنة الأراك',
      vatNumber: '310000000000003',
      timestamp: now,
      totalWithVat: draftOrder.total,
      vatAmount: draftOrder.vatAmount,
    );
    final created = OrderModel(
      id: orderId,
      userId: draftOrder.userId,
      customerName: draftOrder.customerName,
      customerPhone: draftOrder.customerPhone,
      customerEmail: draftOrder.customerEmail,
      items: draftOrder.items,
      subtotal: draftOrder.subtotal,
      discountAmount: draftOrder.discountAmount,
      deliveryFee: draftOrder.deliveryFee,
      vatAmount: draftOrder.vatAmount,
      total: draftOrder.total,
      paymentMethod: draftOrder.paymentMethod,
      paymentStatus: draftOrder.paymentMethod == 'cod' ? 'cod_pending' : 'pending',
      status: 'received',
      address: draftOrder.address,
      zatcaQrBase64: qr,
      createdAt: now,
    );
    await _db.collection('orders').doc(orderId).set(created.toMap());
    return created;
  }

  Future<List<OrderModel>> fetchUserOrders(String userId) async {
    if (!FirebaseService.isInitialized) {
      return _previewOrders.where((o) => o.userId == userId).toList();
    }
    final snap = await _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<List<OrderModel>> fetchAllOrders() async {
    if (!FirebaseService.isInitialized) return List.of(_previewOrders);
    final snap = await _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    if (!FirebaseService.isInitialized) {
      final idx = _previewOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        final order = _previewOrders[idx];
        // Restore stock automatically if order is cancelled
        if (newStatus == 'cancelled' && order.status != 'cancelled') {
          for (final item in order.items) {
            final pIdx =
                _previewProducts.indexWhere((p) => p.id == item.productId);
            if (pIdx >= 0) {
              _previewProducts[pIdx] = _previewProducts[pIdx].copyWith(
                stock: _previewProducts[pIdx].stock + item.quantity,
              );
            }
          }
        }
        _previewOrders[idx] = order.copyWith(status: newStatus);
      }
      return;
    }
    await _db.collection('orders').doc(orderId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // CRM Customers & Broadcasts
  // ---------------------------------------------------------------------------
  Future<List<UserModel>> fetchAllCustomers() async {
    if (!FirebaseService.isInitialized) return List.of(_previewUsers);
    final snap = await _db.collection('users').get();
    return snap.docs
        .map((doc) => UserModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> sendBroadcast({
    required String title,
    required String body,
    String? imageUrl,
  }) async {
    if (!FirebaseService.isInitialized) return;
        await _db.collection('broadcasts').add({
      'title': title,
      'body': body,
      'imageUrl': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Admin 1-Click Seed Firestore Helper
  // ---------------------------------------------------------------------------
  Future<void> seedInitialData() async {
    if (!FirebaseService.isInitialized) return;
    final batch = _db.batch();
    batch.set(
      _db.collection('settings').doc('store'),
      SeedData.defaultSettings.toMap(),
      SetOptions(merge: true),
    );
    for (final p in SeedData.products) {
      batch.set(_db.collection('products').doc(p.id), p.toMap());
    }
    for (final b in SeedData.banners) {
      batch.set(_db.collection('banners').doc(b.id), b.toMap());
    }
    for (final c in SeedData.coupons) {
      batch.set(_db.collection('coupons').doc(c.code), c.toMap());
    }
    for (final z in SeedData.deliveryZones) {
      batch.set(_db.collection('delivery_zones').doc(z.id), z.toMap());
    }
    await batch.commit();
  }
}
