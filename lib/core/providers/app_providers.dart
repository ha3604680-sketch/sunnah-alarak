import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/banner_model.dart';
import '../../models/delivery_zone_model.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../models/store_settings_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../../services/payment_service.dart';
import '../../services/seed_data.dart';

// Services
final firestoreServiceProvider = Provider((ref) => FirestoreService());
final authServiceProvider = Provider((ref) => AuthService());
final connectivityServiceProvider = Provider((ref) => ConnectivityService());
final locationServiceProvider = Provider((ref) => LocationService());
final paymentServiceProvider = Provider((ref) => PaymentService());

// Connectivity stream
final isOnlineProvider = StreamProvider<bool>((ref) {
  return ref.read(connectivityServiceProvider).onStatusChanged;
});

// Store Settings
final storeSettingsProvider =
    AsyncNotifierProvider<StoreSettingsNotifier, StoreSettingsModel>(
  StoreSettingsNotifier.new,
);

class StoreSettingsNotifier extends AsyncNotifier<StoreSettingsModel> {
  @override
  Future<StoreSettingsModel> build() async {
    try {
      return await ref.read(firestoreServiceProvider).fetchSettings();
    } catch (_) {
      return SeedData.defaultSettings;
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await ref.read(firestoreServiceProvider).fetchSettings(),
    );
  }

  Future<void> updateSettings(StoreSettingsModel settings) async {
    await ref.read(firestoreServiceProvider).saveSettings(settings);
    state = AsyncValue.data(settings);
  }
}

// Products
final productsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref.read(firestoreServiceProvider).fetchProducts();
});

final adminProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref
      .read(firestoreServiceProvider)
      .fetchProducts(includeInactive: true);
});

// Banners
final bannersProvider = FutureProvider<List<BannerModel>>((ref) {
  return ref.read(firestoreServiceProvider).fetchBanners();
});

final adminBannersProvider = FutureProvider<List<BannerModel>>((ref) {
  return ref
      .read(firestoreServiceProvider)
      .fetchBanners(includeInactive: true);
});

// Delivery Zones
final deliveryZonesProvider = FutureProvider<List<DeliveryZoneModel>>((ref) {
  return ref.read(firestoreServiceProvider).fetchDeliveryZones();
});

// Selected category filter on Home Screen
final selectedCategoryProvider = StateProvider<String>((ref) => 'all');

// Current User / Guest Auth state
final currentUserProvider =
    StateNotifierProvider<CurrentUserNotifier, UserModel?>(
  (ref) => CurrentUserNotifier(ref.read(authServiceProvider)),
);

class CurrentUserNotifier extends StateNotifier<UserModel?> {
  final AuthService _authService;

  CurrentUserNotifier(this._authService) : super(null) {
    restore();
  }

  Future<void> restore() async {
    state = await _authService.restoreSession();
  }

  void setUser(UserModel? user) {
    state = user;
  }

  Future<void> saveGuest({
    required String name,
    required String phone,
    required String email,
  }) async {
    state = await _authService.saveGuestProfile(
      name: name,
      phone: phone,
      email: email,
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = null;
  }
}

// Customer Orders
final userOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.read(firestoreServiceProvider).fetchUserOrders(user.uid);
});

// Admin Orders
final adminOrdersProvider = FutureProvider<List<OrderModel>>((ref) {
  return ref.read(firestoreServiceProvider).fetchAllOrders();
});

// Admin Customers CRM
final adminCustomersProvider = FutureProvider<List<UserModel>>((ref) {
  return ref.read(firestoreServiceProvider).fetchAllCustomers();
});

// Bottom navigation index
final navIndexProvider = StateProvider<int>((ref) => 0);

// In-app notifications list
class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });
}

final appNotificationsProvider =
    StateProvider<List<AppNotificationItem>>((ref) => [
          AppNotificationItem(
            id: 'welcome',
            title: 'أهلاً بك في سُنَّة الأراك',
            body: 'استخدم كود ARAK15 للحصول على خصم 15% على الطلبات فوق 50 ريال.',
            timestamp: DateTime.now(),
          ),
        ]);
