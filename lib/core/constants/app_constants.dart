/// Core brand and operational constants for Sunnah Al-Arak (سُنَّة الأراك).
abstract final class AppConstants {
  static const String brandNameAr = 'سُنَّة الأراك';
  static const String brandNameEn = 'Sunnah Al-Arak';
  static const String brandTaglineAr = 'سواك طازج يصلك مبرداً كل يوم';
  static const String brandTaglineEn = 'Fresh Miswak Delivered Chilled Daily';

  /// Official Admin Contact Defaults (also editable dynamically from Admin Panel)
  static const String adminWhatsappLocal = '0511595902';
  static const String adminWhatsappIntl = '966511595902';
  static const String adminEmail = 'h0541164191@gmail.com';

  /// Defaults (overridden by Firestore /settings/store)
  static const double defaultVatRate = 15.0;
  static const double defaultFreeDeliveryThreshold = 100.0;
  static const double defaultCodFee = 10.0;
  static const double defaultCodMaxOrderAmount = 500.0;
  static const String defaultVatNumber = '300000000000003';
  static const String defaultAppVersion = '1.0.0';

  /// SharedPreferences keys
  static const String prefLocale = 'app_locale';
  static const String prefGuestProfile = 'guest_profile';
  static const String prefCartItems = 'cart_items_v1';

  /// Default Saudi coordinates (Riyadh center) for map initialization
  static const double defaultLat = 24.7136;
  static const double defaultLng = 46.6753;

  /// Product category identifiers
  static const String categoryAll = 'all';
  static const String categorySingle = 'single';
  static const String categoryBundles = 'bundles';
  static const String categoryGiftBoxes = 'gift_boxes';
  static const String categoryCases = 'cases';

  static const List<String> allCategories = [
    categoryAll,
    categorySingle,
    categoryBundles,
    categoryGiftBoxes,
    categoryCases,
  ];
}
