import 'package:cloud_firestore/cloud_firestore.dart';

/// Product model storing bilingual names & descriptions (`name_ar`, `name_en`,
/// `desc_ar`, `desc_en`), exact pricing, stock count, and miswak specifications.
class ProductModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String descAr;
  final String descEn;
  final double price;
  final double? compareAtPrice;
  final int stock;
  final String category; // single | bundles | gift_boxes | cases
  final String miswakType; // hot | cold | medium
  final String thickness;
  final String length;
  final String storageInstructionsAr;
  final String storageInstructionsEn;
  final List<String> images;
  final bool isFreshToday;
  final bool isActive;
  final int soldCount;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descAr,
    required this.descEn,
    required this.price,
    this.compareAtPrice,
    required this.stock,
    required this.category,
    this.miswakType = 'medium',
    this.thickness = 'متوسط (8-10 مم)',
    this.length = '18 سم',
    this.storageInstructionsAr =
        'يُحفظ مبرداً عند 16°م للحفاظ على الطزاجة والرطوبة.',
    this.storageInstructionsEn =
        'Keep chilled at 16°C to preserve freshness and moisture.',
    this.images = const [],
    this.isFreshToday = true,
    this.isActive = true,
    this.soldCount = 0,
    required this.createdAt,
  });

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
  String localizedDesc(bool isArabic) => isArabic ? descAr : descEn;
  String localizedStorage(bool isArabic) =>
      isArabic ? storageInstructionsAr : storageInstructionsEn;

  bool get isOutOfStock => stock <= 0;
  bool get hasDiscount => compareAtPrice != null && compareAtPrice! > price;
  int get discountPercent => hasDiscount
      ? (((compareAtPrice! - price) / compareAtPrice!) * 100).round()
      : 0;
  String get primaryImage => images.isNotEmpty ? images.first : '';

  ProductModel copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? descAr,
    String? descEn,
    double? price,
    double? compareAtPrice,
    bool clearCompareAtPrice = false,
    int? stock,
    String? category,
    String? miswakType,
    String? thickness,
    String? length,
    String? storageInstructionsAr,
    String? storageInstructionsEn,
    List<String>? images,
    bool? isFreshToday,
    bool? isActive,
    int? soldCount,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      descAr: descAr ?? this.descAr,
      descEn: descEn ?? this.descEn,
      price: price ?? this.price,
      compareAtPrice:
          clearCompareAtPrice ? null : (compareAtPrice ?? this.compareAtPrice),
      stock: stock ?? this.stock,
      category: category ?? this.category,
      miswakType: miswakType ?? this.miswakType,
      thickness: thickness ?? this.thickness,
      length: length ?? this.length,
      storageInstructionsAr:
          storageInstructionsAr ?? this.storageInstructionsAr,
      storageInstructionsEn:
          storageInstructionsEn ?? this.storageInstructionsEn,
      images: images ?? this.images,
      isFreshToday: isFreshToday ?? this.isFreshToday,
      isActive: isActive ?? this.isActive,
      soldCount: soldCount ?? this.soldCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'name_ar': nameAr,
        'name_en': nameEn,
        'desc_ar': descAr,
        'desc_en': descEn,
        'price': double.parse(price.toStringAsFixed(2)),
        'compareAtPrice': compareAtPrice != null
            ? double.parse(compareAtPrice!.toStringAsFixed(2))
            : null,
        'stock': stock,
        'category': category,
        'miswakType': miswakType,
        'thickness': thickness,
        'length': length,
        'storageInstructions_ar': storageInstructionsAr,
        'storageInstructions_en': storageInstructionsEn,
        'images': images,
        'isFreshToday': isFreshToday,
        'isActive': isActive,
        'soldCount': soldCount,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreated = map['createdAt'];
    DateTime created;
    if (rawCreated is Timestamp) {
      created = rawCreated.toDate();
    } else if (rawCreated is String) {
      created = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else {
      created = DateTime.now();
    }

    return ProductModel(
      id: id,
      nameAr: (map['name_ar'] ?? '').toString(),
      nameEn: (map['name_en'] ?? map['name_ar'] ?? '').toString(),
      descAr: (map['desc_ar'] ?? '').toString(),
      descEn: (map['desc_en'] ?? map['desc_ar'] ?? '').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      compareAtPrice: (map['compareAtPrice'] as num?)?.toDouble(),
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      category: (map['category'] ?? 'single').toString(),
      miswakType: (map['miswakType'] ?? 'medium').toString(),
      thickness: (map['thickness'] ?? 'متوسط').toString(),
      length: (map['length'] ?? '18 سم').toString(),
      storageInstructionsAr: (map['storageInstructions_ar'] ??
              'يُحفظ مبرداً عند 16°م للحفاظ على الطزاجة والرطوبة.')
          .toString(),
      storageInstructionsEn: (map['storageInstructions_en'] ??
              'Keep chilled at 16°C to preserve freshness and moisture.')
          .toString(),
      images: (map['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isFreshToday: map['isFreshToday'] == true,
      isActive: map['isActive'] != false,
      soldCount: (map['soldCount'] as num?)?.toInt() ?? 0,
      createdAt: created,
    );
  }
}
