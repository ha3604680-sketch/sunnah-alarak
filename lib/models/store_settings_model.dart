import '../core/constants/app_constants.dart';

/// Dynamic store settings managed from the Admin Panel (/settings/store).
class StoreSettingsModel {
  final double vatRate;
  final String vatNumber;
  final bool pricesIncludeVat;
  final double freeDeliveryThreshold;
  final double defaultDeliveryFee;
  final bool madaEnabled;
  final bool applePayEnabled;
  final bool cardEnabled;
  final bool codEnabled;
  final double codFee;
  final double codMaxOrderAmount;
  final String adminWhatsapp;
  final String adminEmail;
  final String minAppVersion;
  final String latestAppVersion;
  final bool forceUpdate;
  final String updateUrlAndroid;
  final String updateUrlIos;
  final String aboutAr;
  final String aboutEn;
  final String privacyAr;
  final String privacyEn;
  final String termsAr;
  final String termsEn;
  final String returnsAr;
  final String returnsEn;

  const StoreSettingsModel({
    this.vatRate = AppConstants.defaultVatRate,
    this.vatNumber = AppConstants.defaultVatNumber,
    this.pricesIncludeVat = true,
    this.freeDeliveryThreshold = AppConstants.defaultFreeDeliveryThreshold,
    this.defaultDeliveryFee = 15.0,
    this.madaEnabled = true,
    this.applePayEnabled = true,
    this.cardEnabled = true,
    this.codEnabled = true,
    this.codFee = AppConstants.defaultCodFee,
    this.codMaxOrderAmount = AppConstants.defaultCodMaxOrderAmount,
    this.adminWhatsapp = AppConstants.adminWhatsappLocal,
    this.adminEmail = AppConstants.adminEmail,
    this.minAppVersion = '1.0.0',
    this.latestAppVersion = '1.0.0',
    this.forceUpdate = false,
    this.updateUrlAndroid = '',
    this.updateUrlIos = '',
    this.aboutAr =
        'سُنَّة الأراك علامة سعودية متخصصة في توفير السواك الطازج المختار يومياً من أجود مزارع الأراك، محفوظاً ومغلفاً بعناية ليصلك مبرداً بجودة استثنائية.',
    this.aboutEn =
        'Sunnah Al-Arak is a Saudi brand specializing in freshly harvested miswak sourced daily from the finest Arak farms, carefully chilled and packaged to reach you fresh.',
    this.privacyAr =
        'نحترم خصوصية عملائنا ونحمي بياناتهم الشخصية (الاسم، الجوال، البريد الإلكتروني، وموقع التوصيل) ولا نشاركها مع أي طرف ثالث إلا لإتمام عملية التوصيل والدفع الآمن.',
    this.privacyEn =
        'We respect customer privacy and safeguard personal data (name, phone, email, delivery location). Data is only shared with trusted delivery and payment partners.',
    this.termsAr =
        'باستخدام متجر سُنَّة الأراك، فإنك توافق على شروط الطلب والتسعير وضريبة القيمة المضافة 15% وفق أنظمة المملكة العربية السعودية.',
    this.termsEn =
        'By using Sunnah Al-Arak store, you agree to order, pricing, and 15% VAT terms under Saudi Arabian regulations.',
    this.returnsAr =
        'نظراً لأن السواك منتج طبيعي طازج يُحفظ مبرداً، يُقبل الاستبدال أو الاسترجاع خلال 24 ساعة من الاستلام في حال وجود تلف أو خطأ في الطلب بشرط بقاء العبوة محكمة ومبردة.',
    this.returnsEn =
        'Because miswak is a fresh chilled natural product, returns or exchanges are accepted within 24 hours of delivery for damaged or incorrect items kept sealed and chilled.',
  });

  StoreSettingsModel copyWith({
    double? vatRate,
    String? vatNumber,
    bool? pricesIncludeVat,
    double? freeDeliveryThreshold,
    double? defaultDeliveryFee,
    bool? madaEnabled,
    bool? applePayEnabled,
    bool? cardEnabled,
    bool? codEnabled,
    double? codFee,
    double? codMaxOrderAmount,
    String? adminWhatsapp,
    String? adminEmail,
    String? minAppVersion,
    String? latestAppVersion,
    bool? forceUpdate,
    String? aboutAr,
    String? aboutEn,
    String? privacyAr,
    String? privacyEn,
    String? termsAr,
    String? termsEn,
    String? returnsAr,
    String? returnsEn,
  }) {
    return StoreSettingsModel(
      vatRate: vatRate ?? this.vatRate,
      vatNumber: vatNumber ?? this.vatNumber,
      pricesIncludeVat: pricesIncludeVat ?? this.pricesIncludeVat,
      freeDeliveryThreshold:
          freeDeliveryThreshold ?? this.freeDeliveryThreshold,
      defaultDeliveryFee: defaultDeliveryFee ?? this.defaultDeliveryFee,
      madaEnabled: madaEnabled ?? this.madaEnabled,
      applePayEnabled: applePayEnabled ?? this.applePayEnabled,
      cardEnabled: cardEnabled ?? this.cardEnabled,
      codEnabled: codEnabled ?? this.codEnabled,
      codFee: codFee ?? this.codFee,
      codMaxOrderAmount: codMaxOrderAmount ?? this.codMaxOrderAmount,
      adminWhatsapp: adminWhatsapp ?? this.adminWhatsapp,
      adminEmail: adminEmail ?? this.adminEmail,
      minAppVersion: minAppVersion ?? this.minAppVersion,
      latestAppVersion: latestAppVersion ?? this.latestAppVersion,
      forceUpdate: forceUpdate ?? this.forceUpdate,
      updateUrlAndroid: updateUrlAndroid,
      updateUrlIos: updateUrlIos,
      aboutAr: aboutAr ?? this.aboutAr,
      aboutEn: aboutEn ?? this.aboutEn,
      privacyAr: privacyAr ?? this.privacyAr,
      privacyEn: privacyEn ?? this.privacyEn,
      termsAr: termsAr ?? this.termsAr,
      termsEn: termsEn ?? this.termsEn,
      returnsAr: returnsAr ?? this.returnsAr,
      returnsEn: returnsEn ?? this.returnsEn,
    );
  }

  Map<String, dynamic> toMap() => {
        'vatRate': vatRate,
        'vatNumber': vatNumber,
        'pricesIncludeVat': pricesIncludeVat,
        'freeDeliveryThreshold': freeDeliveryThreshold,
        'defaultDeliveryFee': defaultDeliveryFee,
        'madaEnabled': madaEnabled,
        'applePayEnabled': applePayEnabled,
        'cardEnabled': cardEnabled,
        'codEnabled': codEnabled,
        'codFee': codFee,
        'codMaxOrderAmount': codMaxOrderAmount,
        'adminWhatsapp': adminWhatsapp,
        'adminEmail': adminEmail,
        'minAppVersion': minAppVersion,
        'latestAppVersion': latestAppVersion,
        'forceUpdate': forceUpdate,
        'updateUrlAndroid': updateUrlAndroid,
        'updateUrlIos': updateUrlIos,
        'about_ar': aboutAr,
        'about_en': aboutEn,
        'privacy_ar': privacyAr,
        'privacy_en': privacyEn,
        'terms_ar': termsAr,
        'terms_en': termsEn,
        'returns_ar': returnsAr,
        'returns_en': returnsEn,
      };

  factory StoreSettingsModel.fromMap(Map<String, dynamic> map) {
    const defaults = StoreSettingsModel();
    return StoreSettingsModel(
      vatRate: (map['vatRate'] as num?)?.toDouble() ?? defaults.vatRate,
      vatNumber: (map['vatNumber'] ?? defaults.vatNumber).toString(),
      pricesIncludeVat: map['pricesIncludeVat'] ?? defaults.pricesIncludeVat,
      freeDeliveryThreshold:
          (map['freeDeliveryThreshold'] as num?)?.toDouble() ??
              defaults.freeDeliveryThreshold,
      defaultDeliveryFee: (map['defaultDeliveryFee'] as num?)?.toDouble() ??
          defaults.defaultDeliveryFee,
      madaEnabled: map['madaEnabled'] ?? defaults.madaEnabled,
      applePayEnabled: map['applePayEnabled'] ?? defaults.applePayEnabled,
      cardEnabled: map['cardEnabled'] ?? defaults.cardEnabled,
      codEnabled: map['codEnabled'] ?? defaults.codEnabled,
      codFee: (map['codFee'] as num?)?.toDouble() ?? defaults.codFee,
      codMaxOrderAmount: (map['codMaxOrderAmount'] as num?)?.toDouble() ??
          defaults.codMaxOrderAmount,
      adminWhatsapp: (map['adminWhatsapp'] ?? defaults.adminWhatsapp).toString(),
      adminEmail: (map['adminEmail'] ?? defaults.adminEmail).toString(),
      minAppVersion: (map['minAppVersion'] ?? defaults.minAppVersion).toString(),
      latestAppVersion:
          (map['latestAppVersion'] ?? defaults.latestAppVersion).toString(),
      forceUpdate: map['forceUpdate'] == true,
      updateUrlAndroid: (map['updateUrlAndroid'] ?? '').toString(),
      updateUrlIos: (map['updateUrlIos'] ?? '').toString(),
      aboutAr: (map['about_ar'] ?? defaults.aboutAr).toString(),
      aboutEn: (map['about_en'] ?? defaults.aboutEn).toString(),
      privacyAr: (map['privacy_ar'] ?? defaults.privacyAr).toString(),
      privacyEn: (map['privacy_en'] ?? defaults.privacyEn).toString(),
      termsAr: (map['terms_ar'] ?? defaults.termsAr).toString(),
      termsEn: (map['terms_en'] ?? defaults.termsEn).toString(),
      returnsAr: (map['returns_ar'] ?? defaults.returnsAr).toString(),
      returnsEn: (map['returns_en'] ?? defaults.returnsEn).toString(),
    );
  }
}
