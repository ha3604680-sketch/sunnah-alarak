import 'package:flutter/material.dart';

/// Full Arabic (default, RTL) and English (LTR) localization dictionary.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';
  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static AppLocalizations of(BuildContext context) {
    final loc = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return loc ?? const AppLocalizations(Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String tr(String key) => _strings[key]?[isArabic ? 'ar' : 'en'] ?? key;

  String categoryLabel(String category) {
    switch (category) {
      case 'single':
        return tr('cat_single');
      case 'bundles':
        return tr('cat_bundles');
      case 'gift_boxes':
        return tr('cat_gift_boxes');
      case 'cases':
        return tr('cat_cases');
      default:
        return tr('cat_all');
    }
  }

  String miswakTypeLabel(String type) {
    switch (type) {
      case 'hot':
        return tr('type_hot');
      case 'cold':
        return tr('type_cold');
      default:
        return tr('type_medium');
    }
  }

  String orderStatusLabel(String status) {
    switch (status) {
      case 'received':
        return tr('status_received');
      case 'preparing':
        return tr('status_preparing');
      case 'out_for_delivery':
        return tr('status_out_for_delivery');
      case 'delivered':
        return tr('status_delivered');
      case 'cancelled':
        return tr('status_cancelled');
      default:
        return status;
    }
  }

  String paymentMethodLabel(String method) {
    switch (method) {
      case 'mada':
        return tr('pay_mada');
      case 'apple_pay':
        return tr('pay_apple_pay');
      case 'card':
        return tr('pay_card');
      case 'cod':
        return tr('pay_cod');
      default:
        return method;
    }
  }

  static const Map<String, Map<String, String>> _strings = {
    // Brand & General
    'app_name': {'ar': 'سُنَّة الأراك', 'en': 'Sunnah Al-Arak'},
    'tagline': {
      'ar': 'سواك طازج يصلك مبرداً كل يوم',
      'en': 'Fresh Miswak Delivered Chilled Daily',
    },
    'switch_lang': {'ar': 'EN', 'en': 'عربي'},
    'retry': {'ar': 'إعادة المحاولة', 'en': 'Retry'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
    'confirm': {'ar': 'تأكيد', 'en': 'Confirm'},
    'save': {'ar': 'حفظ', 'en': 'Save'},
    'close': {'ar': 'إغلاق', 'en': 'Close'},
    'delete': {'ar': 'حذف', 'en': 'Delete'},
    'edit': {'ar': 'تعديل', 'en': 'Edit'},
    'add': {'ar': 'إضافة', 'en': 'Add'},
    'search': {'ar': 'بحث...', 'en': 'Search...'},
    'loading': {'ar': 'جاري التحميل...', 'en': 'Loading...'},
    'offline_title': {
      'ar': 'لا يوجد اتصال بالإنترنت',
      'en': 'No Internet Connection',
    },
    'offline_desc': {
      'ar': 'تحقق من اتصال الشبكة ثم أعد المحاولة.',
      'en': 'Please check your network connection and try again.',
    },
    'error_title': {'ar': 'حدث خطأ غير متوقع', 'en': 'Something went wrong'},
    'update_required_title': {
      'ar': 'تحديث إجباري متوفر',
      'en': 'Mandatory Update Available',
    },
    'update_required_desc': {
      'ar': 'يرجى تحديث تطبيق سُنَّة الأراك إلى أحدث إصدار لمتابعة التسوق.',
      'en': 'Please update Sunnah Al-Arak to the latest version to continue.',
    },
    'update_now': {'ar': 'تحديث الآن', 'en': 'Update Now'},
    'demo_banner': {
      'ar': 'وضع المعاينة: اربط مفاتيح Firebase للتفعيل الكامل',
      'en': 'Preview Mode: Configure Firebase keys for live sync',
    },

    // Navigation
    'nav_home': {'ar': 'الرئيسية', 'en': 'Home'},
    'nav_cart': {'ar': 'السلة', 'en': 'Cart'},
    'nav_orders': {'ar': 'طلباتي', 'en': 'Orders'},
    'nav_settings': {'ar': 'حسابي', 'en': 'Account'},

    // Auth
    'auth_title': {'ar': 'أهلاً بك في سُنَّة الأراك', 'en': 'Welcome to Sunnah Al-Arak'},
    'auth_subtitle': {
      'ar': 'سجّل برقم جوالك السعودي أو تابع كزائر للطلب السريع',
      'en': 'Sign in with your Saudi mobile or continue as guest',
    },
    'phone_label': {'ar': 'رقم الجوال السعودي', 'en': 'Saudi Mobile Number'},
    'phone_hint': {'ar': '05xxxxxxxx', 'en': '05xxxxxxxx'},
    'phone_invalid': {
      'ar': 'أدخل رقم جوال سعودي صحيح (10 أرقام تبدأ بـ 05)',
      'en': 'Enter a valid Saudi mobile (10 digits starting with 05)',
    },
    'send_otp': {'ar': 'إرسال رمز التحقق', 'en': 'Send Verification Code'},
    'otp_label': {'ar': 'رمز التحقق (OTP)', 'en': 'Verification Code (OTP)'},
    'verify_otp': {'ar': 'تحقق ودخول', 'en': 'Verify & Sign In'},
    'continue_guest': {'ar': 'المتابعة كزائر', 'en': 'Continue as Guest'},
    'admin_login': {'ar': 'دخول الإدارة', 'en': 'Admin Sign In'},
    'email_label': {'ar': 'البريد الإلكتروني', 'en': 'Email Address'},
    'email_invalid': {
      'ar': 'أدخل بريداً إلكترونياً صحيحاً',
      'en': 'Enter a valid email address',
    },
    'password_label': {'ar': 'كلمة المرور', 'en': 'Password'},
    'name_label': {'ar': 'الاسم الكامل', 'en': 'Full Name'},
    'name_invalid': {
      'ar': 'يرجى كتابة الاسم الكامل',
      'en': 'Please enter your full name',
    },
    'sign_out': {'ar': 'تسجيل الخروج', 'en': 'Sign Out'},
    'sign_in': {'ar': 'تسجيل الدخول', 'en': 'Sign In'},
    'guest_mode': {'ar': 'حساب زائر', 'en': 'Guest Checkout'},

    // Home & Categories
    'cat_all': {'ar': 'الكل', 'en': 'All'},
    'cat_single': {'ar': 'سواك مفرد', 'en': 'Single Miswak'},
    'cat_bundles': {'ar': 'ربطات توفير', 'en': 'Value Bundles'},
    'cat_gift_boxes': {'ar': 'علب هدايا', 'en': 'Gift Boxes'},
    'cat_cases': {'ar': 'حافظات سواك', 'en': 'Miswak Cases'},
    'fresh_today': {'ar': 'طازج اليوم', 'en': 'Fresh Today'},
    'out_of_stock': {'ar': 'نفدت الكمية', 'en': 'Out of Stock'},
    'add_to_cart': {'ar': 'أضف للسلة', 'en': 'Add to Cart'},
    'added_to_cart': {'ar': 'تمت الإضافة إلى السلة', 'en': 'Added to cart'},
    'no_products': {
      'ar': 'لا توجد منتجات في هذا التصنيف حالياً',
      'en': 'No products found in this category',
    },
    'discount_badge': {'ar': 'خصم', 'en': 'SALE'},
    'notifications': {'ar': 'الإشعارات', 'en': 'Notifications'},
    'no_notifications': {
      'ar': 'لا توجد إشعارات جديدة',
      'en': 'No new notifications',
    },

    // Product Details
    'product_details': {'ar': 'تفاصيل المنتج', 'en': 'Product Details'},
    'miswak_specs': {'ar': 'مواصفات العود', 'en': 'Miswak Specifications'},
    'spec_type': {'ar': 'نوع العود', 'en': 'Taste / Strength'},
    'spec_thickness': {'ar': 'السماكة', 'en': 'Thickness'},
    'spec_length': {'ar': 'الطول', 'en': 'Length'},
    'spec_storage': {'ar': 'تعليمات الحفظ', 'en': 'Storage Instructions'},
    'default_storage': {
      'ar': 'يُحفظ مبرداً عند 16°م للحفاظ على الطزاجة والرطوبة.',
      'en': 'Keep chilled at 16°C to preserve freshness and moisture.',
    },
    'type_hot': {'ar': 'حار', 'en': 'Hot / Strong'},
    'type_cold': {'ar': 'بارد', 'en': 'Cool / Mild'},
    'type_medium': {'ar': 'متوسط', 'en': 'Medium'},
    'stock_available': {'ar': 'المتوفر بالمخزون', 'en': 'In Stock'},
    'max_stock_reached': {
      'ar': 'وصلت للحد الأقصى المتوفر في المخزون',
      'en': 'Maximum available stock reached',
    },
    'similar_products': {'ar': 'منتجات مشابهة', 'en': 'Similar Products'},
    'quantity': {'ar': 'الكمية', 'en': 'Quantity'},

    // Cart & Coupons
    'cart_title': {'ar': 'سلة المشتريات', 'en': 'Shopping Cart'},
    'cart_empty': {'ar': 'سلتك فارغة حالياً', 'en': 'Your cart is empty'},
    'start_shopping': {'ar': 'تصفح المنتجات', 'en': 'Browse Products'},
    'promo_hint': {'ar': 'أدخل كود الخصم', 'en': 'Enter promo code'},
    'apply_promo': {'ar': 'تطبيق', 'en': 'Apply'},
    'remove_promo': {'ar': 'إزالة', 'en': 'Remove'},
    'promo_applied': {'ar': 'تم تطبيق الكوبون', 'en': 'Promo applied'},
    'promo_invalid': {'ar': 'الكوبون غير صالح أو غير مفعل', 'en': 'Invalid or inactive coupon'},
    'promo_expired': {'ar': 'انتهت صلاحية الكوبون', 'en': 'Coupon has expired'},
    'promo_exhausted': {
      'ar': 'تجاوز الكوبون الحد الأقصى للاستخدام',
      'en': 'Coupon usage limit reached',
    },
    'promo_min_order': {
      'ar': 'الحد الأدنى لتفعيل الكوبون',
      'en': 'Minimum order required',
    },
    'promo_single_only': {
      'ar': 'يُسمح بكوبون واحد فقط لكل طلب',
      'en': 'Only one coupon allowed per order',
    },
    'free_delivery_unlocked': {
      'ar': 'مبارك! حصلت على توصيل مجاني',
      'en': 'Congrats! You unlocked FREE delivery',
    },
    'free_delivery_remaining': {
      'ar': 'أضف بقيمة {amount} للحصول على توصيل مجاني',
      'en': 'Add {amount} more for FREE delivery',
    },
    'subtotal': {'ar': 'المجموع الفرعي', 'en': 'Subtotal'},
    'discount': {'ar': 'الخصم', 'en': 'Discount'},
    'delivery_fee': {'ar': 'رسوم التوصيل', 'en': 'Delivery Fee'},
    'free': {'ar': 'مجاني', 'en': 'FREE'},
    'cod_fee': {'ar': 'رسوم الدفع عند الاستلام', 'en': 'Cash on Delivery Fee'},
    'vat_label': {'ar': 'ضريبة القيمة المضافة ({rate}%)', 'en': 'VAT ({rate}%)'},
    'vat_included_note': {
      'ar': 'الأسعار شاملة ضريبة القيمة المضافة',
      'en': 'Prices include VAT',
    },
    'grand_total': {'ar': 'الإجمالي المستحق', 'en': 'Total Due'},
    'proceed_checkout': {'ar': 'إتمام الطلب', 'en': 'Proceed to Checkout'},

    // Checkout & Payment
    'checkout_title': {'ar': 'إتمام الطلب والتوصيل', 'en': 'Checkout & Delivery'},
    'customer_info': {'ar': 'بيانات العميل', 'en': 'Customer Information'},
    'delivery_location': {'ar': 'عنوان وموقع التوصيل', 'en': 'Delivery Location'},
    'use_my_gps': {'ar': 'تحديد موقعي الحالي (GPS)', 'en': 'Use My Current Location (GPS)'},
    'city_label': {'ar': 'المدينة', 'en': 'City'},
    'district_label': {'ar': 'الحي', 'en': 'District'},
    'street_label': {'ar': 'اسم الشارع', 'en': 'Street Name'},
    'building_label': {
      'ar': 'رقم المبنى / ملاحظات للمندوب',
      'en': 'Building No. / Courier Notes',
    },
    'map_link': {'ar': 'رابط خرائط جوجل', 'en': 'Google Maps Link'},
    'payment_method': {'ar': 'طريقة الدفع', 'en': 'Payment Method'},
    'pay_mada': {'ar': 'مدى (Mada)', 'en': 'Mada'},
    'pay_apple_pay': {'ar': 'Apple Pay', 'en': 'Apple Pay'},
    'pay_card': {'ar': 'بطاقة ائتمانية (Visa / MasterCard)', 'en': 'Credit Card (Visa / MasterCard)'},
    'pay_cod': {'ar': 'الدفع عند الاستلام', 'en': 'Cash on Delivery'},
    'cod_max_exceeded': {
      'ar': 'الدفع عند الاستلام متاح فقط للطلبات حتى',
      'en': 'COD is only available for orders up to',
    },
    'place_order': {'ar': 'تأكيد الطلب والدفع', 'en': 'Confirm Order & Pay'},
    'order_processing': {'ar': 'جاري تأكيد الطلب بأمان...', 'en': 'Securely confirming order...'},
    'order_success_title': {'ar': 'تم استلام طلبك بنجاح!', 'en': 'Order Confirmed!'},
    'order_success_desc': {
      'ar': 'تم إرسال إشعار فوري للإدارة وتجهيز فاتورتك الضريبية.',
      'en': 'Management has been notified immediately and your tax invoice is ready.',
    },
    'view_invoice': {'ar': 'عرض الفاتورة', 'en': 'View Invoice'},
    'track_order': {'ar': 'تتبع الطلب', 'en': 'Track Order'},
    'order_duplicate_guard': {
      'ar': 'جاري معالجة طلبك بالفعل، يرجى الانتظار...',
      'en': 'Your order is already being processed, please wait...',
    },
    'payment_pending_webhook': {
      'ar': 'بانتظار تأكيد بوابة الدفع الرسمي...',
      'en': 'Awaiting official payment gateway confirmation...',
    },

    // Orders & Tracking
    'orders_title': {'ar': 'طلباتي', 'en': 'My Orders'},
    'no_orders': {'ar': 'لم تقم بأي طلبات بعد', 'en': 'You have no orders yet'},
    'reorder': {'ar': 'إعادة الطلب', 'en': 'Reorder'},
    'order_number': {'ar': 'رقم الطلب', 'en': 'Order Number'},
    'order_date': {'ar': 'التاريخ والوقت', 'en': 'Date & Time'},
    'status_received': {'ar': 'تم استلام الطلب', 'en': 'Order Received'},
    'status_preparing': {'ar': 'جاري التجهيز والتغليف', 'en': 'Preparing & Packing'},
    'status_out_for_delivery': {'ar': 'خرج مع المندوب', 'en': 'Out for Delivery'},
    'status_delivered': {'ar': 'تم التوصيل', 'en': 'Delivered'},
    'status_cancelled': {'ar': 'ملغي', 'en': 'Cancelled'},
    'contact_whatsapp': {'ar': 'تواصل عبر واتساب', 'en': 'Contact via WhatsApp'},

    // Invoice
    'invoice_title': {'ar': 'فاتورة ضريبية مبسطة', 'en': 'Simplified Tax Invoice'},
    'vat_number': {'ar': 'الرقم الضريبي', 'en': 'VAT Number'},
    'print_pdf': {'ar': 'طباعة / مشاركة PDF', 'en': 'Print / Share PDF'},
    'zatca_note': {
      'ar': 'رمز QR متوافق مع متطلبات هيئة الزكاة والضريبة والجمارك (ZATCA)',
      'en': 'QR code compliant with Saudi ZATCA e-invoicing requirements',
    },
    'item': {'ar': 'الصنف', 'en': 'Item'},
    'qty': {'ar': 'الكمية', 'en': 'Qty'},
    'price': {'ar': 'السعر', 'en': 'Price'},
    'total': {'ar': 'الإجمالي', 'en': 'Total'},

    // Settings & Legal
    'settings_title': {'ar': 'الإعدادات والحساب', 'en': 'Settings & Account'},
    'language': {'ar': 'اللغة', 'en': 'Language'},
    'admin_panel': {'ar': 'لوحة تحكم الإدارة', 'en': 'Admin Control Panel'},
    'legal_about': {'ar': 'من نحن', 'en': 'About Us'},
    'legal_privacy': {'ar': 'سياسة الخصوصية', 'en': 'Privacy Policy'},
    'legal_terms': {'ar': 'الشروط والأحكام', 'en': 'Terms & Conditions'},
    'legal_returns': {
      'ar': 'سياسة الاستبدال والاسترجاع للمنتجات الطازجة',
      'en': 'Fresh Products Return & Exchange Policy',
    },
    'contact_support': {'ar': 'الدعم والتواصل الرسمي', 'en': 'Official Support'},

    // Admin Panel
    'admin_dashboard': {'ar': 'الإحصائيات', 'en': 'Dashboard'},
    'admin_products': {'ar': 'المنتجات والمخزون', 'en': 'Products & Stock'},
    'admin_orders': {'ar': 'الطلبات', 'en': 'Orders'},
    'admin_marketing': {'ar': 'البانرات والكوبونات', 'en': 'Banners & Coupons'},
    'admin_settings': {'ar': 'الإعدادات المالية', 'en': 'Store Settings'},
    'admin_crm': {'ar': 'العملاء والحملات', 'en': 'CRM & Broadcasts'},
    'export_csv': {'ar': 'تصدير CSV / Excel', 'en': 'Export CSV / Excel'},
    'seed_sample_data': {'ar': 'تحميل بيانات أولية', 'en': 'Seed Initial Data'},
    'send_broadcast': {'ar': 'إرسال الحملة للجميع', 'en': 'Send Broadcast to All'},
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
