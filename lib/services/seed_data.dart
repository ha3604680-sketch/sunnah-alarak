import '../models/banner_model.dart';
import '../models/coupon_model.dart';
import '../models/delivery_zone_model.dart';
import '../models/product_model.dart';
import '../models/store_settings_model.dart';
import '../models/user_model.dart';

/// Realistic initial catalog for سُنَّة الأراك (Sunnah Al-Arak).
/// Used automatically in Preview Mode and available as 1-click Firestore seeding
/// inside the Admin Dashboard.
abstract final class SeedData {
  static StoreSettingsModel get defaultSettings => const StoreSettingsModel();

  static List<BannerModel> get banners => const [
        BannerModel(
          id: 'b1',
          imageUrl:
              'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=1200&q=80',
          titleAr: 'سواك الأراك الطازج يومياً',
          titleEn: 'Fresh Daily Harvested Miswak',
          subtitleAr: 'يُقطف ويُغلف مبرداً عند 16°م ليصلك بأعلى طزاجة',
          subtitleEn: 'Harvested and chilled at 16°C for peak freshness',
          targetType: 'product',
          targetValue: 'p1',
          sortOrder: 0,
        ),
        BannerModel(
          id: 'b2',
          imageUrl:
              'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=1200&q=80',
          titleAr: 'خصم 15% على ربطات التوفير',
          titleEn: '15% OFF Value Bundles',
          subtitleAr: 'استخدم الكود ARAK15 عند تجاوز السلة 50 ريال',
          subtitleEn: 'Use code ARAK15 on orders above 50 SAR',
          targetType: 'coupon',
          targetValue: 'ARAK15',
          sortOrder: 1,
        ),
        BannerModel(
          id: 'b3',
          imageUrl:
              'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=1200&q=80',
          titleAr: 'علب هدايا فاخرة بلمسة ذهبية',
          titleEn: 'Luxury Gold-Trimmed Gift Boxes',
          subtitleAr: 'مثالية للإهداء في رمضان والعيد والمناسبات',
          subtitleEn: 'Ideal for Ramadan, Eid, and special occasions',
          targetType: 'product',
          targetValue: 'p4',
          sortOrder: 2,
        ),
      ];

  static List<ProductModel> get products => [
        ProductModel(
          id: 'p1',
          nameAr: 'سواك أراك فاخر مفرد (حار)',
          nameEn: 'Premium Single Arak Miswak (Hot)',
          descAr:
              'عود أراك طبيعي طازج مقطوف حديثاً من مزارع جازان، بطعم حار منعش وفعالية عالية لتنظيف الأسنان وتعطير الفم.',
          descEn:
              'Freshly harvested natural Arak stick from Jazan farms with a strong refreshing taste and rich natural fibers.',
          price: 12.00,
          compareAtPrice: 15.00,
          stock: 48,
          category: 'single',
          miswakType: 'hot',
          thickness: 'متوسط - سميك (9-11 مم)',
          length: '18 سم',
          images: const [
            'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80',
            'https://images.unsplash.com/photo-1505576399279-565b52d4ac71?w=800&q=80',
          ],
          isFreshToday: true,
          soldCount: 145,
          createdAt: DateTime(2026, 12, 1),
        ),
        ProductModel(
          id: 'p2',
          nameAr: 'سواك أراك طازج مفرد (بارد)',
          nameEn: 'Fresh Single Arak Miswak (Cool)',
          descAr:
              'عود أراك طري ولطيف على اللثة الحساسة بطعم بارد هادئ، مغلف بتفريغ الهواء لحفظ الرطوبة الطبيعية.',
          descEn:
              'Gentle, tender Arak stick ideal for sensitive gums with a mild cool taste, vacuum-sealed for freshness.',
          price: 12.00,
          stock: 35,
          category: 'single',
          miswakType: 'cold',
          thickness: 'متوسط (7-9 مم)',
          length: '17 سم',
          images: const [
            'https://images.unsplash.com/photo-1505576399279-565b52d4ac71?w=800&q=80',
          ],
          isFreshToday: true,
          soldCount: 98,
          createdAt: DateTime(2026, 12, 2),
        ),
        ProductModel(
          id: 'p3',
          nameAr: 'ربطة التوفير (5 أعواد طازجة)',
          nameEn: 'Value Bundle (5 Fresh Sticks)',
          descAr:
              'تشكيلة منتقاة من 5 أعواد أراك متوسطة الحرارة، تكفي لمدة شهر كامل مع التبريد الصحيح.',
          descEn:
              'Curated bundle of 5 medium-strength fresh Arak sticks, enough for a full month when stored chilled.',
          price: 49.00,
          compareAtPrice: 60.00,
          stock: 26,
          category: 'bundles',
          miswakType: 'medium',
          thickness: 'متوسط (8-10 مم)',
          length: '18 سم',
          images: const [
            'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800&q=80',
          ],
          isFreshToday: true,
          soldCount: 210,
          createdAt: DateTime(2026, 12, 3),
        ),
        ProductModel(
          id: 'p4',
          nameAr: 'علبة هدايا سُنَّة الأراك الملكية',
          nameEn: 'Sunnah Al-Arak Royal Gift Box',
          descAr:
              'علبة فاخرة باللون الزمردي والذهبي تحتوي على 6 أعواد فاخرة مغلفة فردياً مع حافظة سفر أنيقة وبطاقة إهداء.',
          descEn:
              'Emerald and gold luxury gift box featuring 6 individually sealed premium sticks, a sleek travel case, and a gift card.',
          price: 119.00,
          compareAtPrice: 145.00,
          stock: 14,
          category: 'gift_boxes',
          miswakType: 'medium',
          thickness: 'فاخر (9-11 مم)',
          length: '18 سم',
          images: const [
            'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=800&q=80',
          ],
          isFreshToday: false,
          soldCount: 84,
          createdAt: DateTime(2026, 12, 4),
        ),
        ProductModel(
          id: 'p5',
          nameAr: 'ربطة العائلة (12 عود أراك)',
          nameEn: 'Family Bundle (12 Arak Sticks)',
          descAr:
              'الاختيار الأوفر للعائلة: 12 عوداً طازجاً مقسمة بين حار وبارد ومتوسط في أكياس محكمة التبريد.',
          descEn:
              'Best-value family pack with 12 fresh sticks (assorted hot, cool, and medium) in chilled resealable pouches.',
          price: 105.00,
          compareAtPrice: 138.00,
          stock: 4, // Low stock alert example for Admin Dashboard
          category: 'bundles',
          miswakType: 'medium',
          thickness: 'متنوع (7-11 مم)',
          length: '17-19 سم',
          images: const [
            'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800&q=80',
          ],
          isFreshToday: true,
          soldCount: 132,
          createdAt: DateTime(2026, 12, 5),
        ),
        ProductModel(
          id: 'p6',
          nameAr: 'حافظة سواك معدنية مهواة (أخضر زمردي)',
          nameEn: 'Ventilated Metal Miswak Case (Emerald)',
          descAr:
              'حافظة صحية أنيقة تحافظ على رطوبة العود ونظافته في الجيب أو الحقيبة بفتحات تهوية ذكية.',
          descEn:
              'Sleek hygienic travel case keeping your miswak clean and fresh in pocket or bag with micro-ventilation.',
          price: 25.00,
          stock: 30,
          category: 'cases',
          miswakType: 'medium',
          thickness: 'متوافقة مع جميع الأحجام',
          length: '19.5 سم',
          storageInstructionsAr: 'تُغسل بالماء الدافئ وتُجفف جيداً أسبوعياً.',
          storageInstructionsEn: 'Wash with warm water and dry weekly.',
          images: const [
            'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800&q=80',
          ],
          isFreshToday: false,
          soldCount: 76,
          createdAt: DateTime(2026, 12, 6),
        ),
        ProductModel(
          id: 'p7',
          nameAr: 'سواك أراك ملكي محدود (موسم خاص)',
          nameEn: 'Limited Royal Reserve Miswak',
          descAr:
              'إصدار موسمي نادر من أعواد الأراك السميكة الطرية برائحة عطرية طبيعية مميزة.',
          descEn:
              'Rare seasonal reserve of thick tender Arak sticks with distinct natural aroma.',
          price: 29.00,
          stock: 0, // Out of stock demo to verify disabled button & badge
          category: 'single',
          miswakType: 'hot',
          thickness: 'سميك فاخر (11-13 مم)',
          length: '19 سم',
          images: const [
            'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80',
          ],
          isFreshToday: false,
          soldCount: 61,
          createdAt: DateTime(2026, 12, 7),
        ),
      ];

  static List<CouponModel> get coupons => [
        CouponModel(
          code: 'ARAK15',
          type: CouponType.percent,
          value: 15,
          minOrderAmount: 50,
          maxUses: 500,
          usedCount: 12,
          expiresAt: DateTime(2027, 12, 31),
          isActive: true,
        ),
        CouponModel(
          code: 'WELCOME10',
          type: CouponType.fixed,
          value: 10,
          minOrderAmount: 30,
          maxUses: 1000,
          usedCount: 45,
          expiresAt: DateTime(2027, 12, 31),
          isActive: true,
        ),
      ];

  static List<DeliveryZoneModel> get deliveryZones => const [
        DeliveryZoneModel(
          id: 'z1',
          cityAr: 'الرياض',
          cityEn: 'Riyadh',
          districtAr: 'شمال الرياض',
          districtEn: 'North Riyadh',
          fee: 15.00,
        ),
        DeliveryZoneModel(
          id: 'z2',
          cityAr: 'الرياض',
          cityEn: 'Riyadh',
          districtAr: 'شرق / وسط الرياض',
          districtEn: 'East / Central Riyadh',
          fee: 15.00,
        ),
        DeliveryZoneModel(
          id: 'z3',
          cityAr: 'جدة',
          cityEn: 'Jeddah',
          districtAr: 'جميع الأحياء',
          districtEn: 'All Districts',
          fee: 18.00,
        ),
        DeliveryZoneModel(
          id: 'z4',
          cityAr: 'مكة المكرمة',
          cityEn: 'Makkah',
          districtAr: 'جميع الأحياء',
          districtEn: 'All Districts',
          fee: 20.00,
        ),
        DeliveryZoneModel(
          id: 'z5',
          cityAr: 'المدينة المنورة',
          cityEn: 'Madinah',
          districtAr: 'جميع الأحياء',
          districtEn: 'All Districts',
          fee: 20.00,
        ),
        DeliveryZoneModel(
          id: 'z6',
          cityAr: 'الدمام والخبر',
          cityEn: 'Dammam & Khobar',
          districtAr: 'المنطقة الشرقية',
          districtEn: 'Eastern Province',
          fee: 22.00,
        ),
      ];

  static List<UserModel> get sampleCustomers => [
        UserModel(
          uid: 'demo_c1',
          name: 'عبدالله العتيبي',
          phone: '0551234567',
          email: 'abdullah@example.com',
          orderCount: 4,
          totalSpent: 342.00,
          createdAt: DateTime(2026, 11, 10),
        ),
        UserModel(
          uid: 'demo_c2',
          name: 'نورة القحطاني',
          phone: '0509876543',
          email: 'noura@example.com',
          orderCount: 2,
          totalSpent: 224.00,
          createdAt: DateTime(2026, 11, 22),
        ),
      ];
}
